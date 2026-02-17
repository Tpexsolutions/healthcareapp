import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:libsignal_protocol_dart/libsignal_protocol_dart.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

class E2eeService {
  static final E2eeService _instance = E2eeService._internal();
  factory E2eeService() => _instance;
  E2eeService._internal();

  static const FlutterSecureStorage _secure = FlutterSecureStorage();
  final ApiClient _apiClient = ApiClient();

  static const _kIdentityKeyPair = 'identityKeyPair';
  static const _kRegistrationId = 'registrationId';
  static const _kSignedPreKey = 'signedPreKey';
  static const _kPreKeys = 'preKeys';

  String _nr(String role) {
    final r = role.trim().toLowerCase();
    if (r == 'doctors') return 'doctor';
    if (r == 'patients') return 'patient';
    return r;
  }
  String _np(String profileId) => profileId.trim();

  Future<String> _scope() async {
    final userId = (await StorageService.getUserId())?.trim();
    if (userId != null && userId.isNotEmpty) return 'e2ee.$userId';
    return 'e2ee.unknown';
  }

  String _k(String scope, String name) => '$scope.$name';
  String _kSession(String scope, String role, String profileId) => '$scope.session.$role:$profileId.1';
  String _kTrustedIdentity(String scope, String role, String profileId) => '$scope.trustedIdentity.$role:$profileId';

  Future<void> ensureInitialized() async {
    final scope = await _scope();
    final existing = await _secure.read(key: _k(scope, _kIdentityKeyPair));
    if (existing != null && existing.trim().isNotEmpty) return;

    final identityKeyPair = generateIdentityKeyPair();
    final registrationId = generateRegistrationId(false);

    final signedPreKey = generateSignedPreKey(identityKeyPair, 0);
    final preKeys = generatePreKeys(0, 50);

    await _secure.write(key: _k(scope, _kIdentityKeyPair), value: base64Encode(identityKeyPair.serialize()));
    await _secure.write(key: _k(scope, _kRegistrationId), value: registrationId.toString());
    await _secure.write(key: _k(scope, _kSignedPreKey), value: base64Encode(signedPreKey.serialize()));

    final encodedPreKeys = preKeys
        .map((p) => {
              'id': p.id,
              'record': base64Encode(p.serialize()),
            })
        .toList(growable: false);
    await _secure.write(key: _k(scope, _kPreKeys), value: jsonEncode(encodedPreKeys));
  }

  Future<IdentityKeyPair> _loadIdentityKeyPair(String scope) async {
    final raw = await _secure.read(key: _k(scope, _kIdentityKeyPair));
    if (raw == null || raw.trim().isEmpty) {
      throw Exception('E2EE not initialized');
    }
    return IdentityKeyPair.fromSerialized(base64Decode(raw));
  }

  Future<int> _loadRegistrationId(String scope) async {
    final raw = await _secure.read(key: _k(scope, _kRegistrationId));
    if (raw == null || raw.trim().isEmpty) {
      throw Exception('E2EE not initialized');
    }
    return int.parse(raw);
  }

  Future<SignedPreKeyRecord> _loadSignedPreKey(String scope) async {
    final raw = await _secure.read(key: _k(scope, _kSignedPreKey));
    if (raw == null || raw.trim().isEmpty) {
      throw Exception('E2EE not initialized');
    }
    return SignedPreKeyRecord.fromSerialized(base64Decode(raw));
  }

  Future<List<PreKeyRecord>> _loadPreKeys(String scope) async {
    final raw = await _secure.read(key: _k(scope, _kPreKeys));
    if (raw == null || raw.trim().isEmpty) {
      throw Exception('E2EE not initialized');
    }
    final list = (jsonDecode(raw) as List).cast<dynamic>();
    return list.map((e) {
      final m = (e as Map).cast<String, dynamic>();
      return PreKeyRecord.fromBuffer(base64Decode((m['record'] as String?) ?? ''));
    }).toList(growable: false);
  }

  Future<void> publishMyBundle() async {
    await ensureInitialized();

    final scope = await _scope();

    final token = await StorageService.getAuthToken();
    if (token == null || token.trim().isEmpty) {
      throw Exception('Unauthorized. Please login again.');
    }

    final identityKeyPair = await _loadIdentityKeyPair(scope);
    final regId = await _loadRegistrationId(scope);
    final signedPreKey = await _loadSignedPreKey(scope);
    final preKeys = await _loadPreKeys(scope);

    final body = {
      'registrationId': regId,
      'identityKey': base64Encode(identityKeyPair.getPublicKey().serialize()),
      'signedPreKey': {
        'id': signedPreKey.id,
        'publicKey': base64Encode(signedPreKey.getKeyPair().publicKey.serialize()),
        'signature': base64Encode(signedPreKey.signature),
      },
      'preKeys': preKeys
          .map((p) => {
                'id': p.id,
                'publicKey': base64Encode(p.getKeyPair().publicKey.serialize()),
              })
          .toList(growable: false),
    };

    try {
      final response = await _apiClient.dio.put(
        ApiEndpoints.e2eeMyBundle,
        data: body,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return;
      }

      throw Exception(response.data['message'] ?? 'Failed to publish key bundle');
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      final msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : (e.message ?? 'Failed to publish key bundle');
      throw Exception(status != null ? '$msg (HTTP $status)' : msg);
    }
  }

  Future<Map<String, dynamic>> fetchPeerBundle({
    required String peerRole,
    required String peerProfileId,
  }) async {
    final token = await StorageService.getAuthToken();
    if (token == null || token.trim().isEmpty) {
      throw Exception('Unauthorized. Please login again.');
    }

    final role = _nr(peerRole);
    final profileId = peerProfileId.trim();

    try {
      final response = await _apiClient.dio.get(
        ApiEndpoints.e2eePeerBundle(role, profileId),
        options: Options(headers: {'Authorization': 'Bearer $token'}),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      throw Exception(response.data['message'] ?? 'Failed to fetch peer key bundle');
    } on DioException catch (e) {
      final status = e.response?.statusCode;
      final data = e.response?.data;
      final msg = (data is Map && data['message'] != null)
          ? data['message'].toString()
          : (e.message ?? 'Failed to fetch peer key bundle');

      if (status == 404) {
        try {
          await Future.delayed(const Duration(milliseconds: 400));
          final retry = await _apiClient.dio.get(
            ApiEndpoints.e2eePeerBundle(role, profileId),
            options: Options(headers: {'Authorization': 'Bearer $token'}),
          );
          if (retry.statusCode == 200 && retry.data['success'] == true) {
            return Map<String, dynamic>.from(retry.data as Map);
          }
        } catch (_) {
          // Ignore retry errors.
        }

        final altRole = role.endsWith('s')
            ? role.substring(0, role.length - 1)
            : (role == 'doctor'
                ? 'doctors'
                : (role == 'patient'
                    ? 'patients'
                    : role));
        if (altRole != role) {
          try {
            final retryAlt = await _apiClient.dio.get(
              ApiEndpoints.e2eePeerBundle(altRole, profileId),
              options: Options(headers: {'Authorization': 'Bearer $token'}),
            );
            if (retryAlt.statusCode == 200 && retryAlt.data['success'] == true) {
              return Map<String, dynamic>.from(retryAlt.data as Map);
            }
          } catch (_) {
            // Ignore retry errors.
          }
        }
        throw Exception('Encryption keys not available for this user yet. Ask them to login once and try again.');
      }

      throw Exception(status != null ? '$msg (HTTP $status)' : msg);
    }
  }

  Future<void> _ensureSessionForPeer({
    required String peerRole,
    required String peerProfileId,
  }) async {
    await ensureInitialized();

    final role = _nr(peerRole);
    final profileId = _np(peerProfileId);
    final scope = await _scope();

    final sessionRaw = await _secure.read(key: _kSession(scope, role, profileId));
    if (sessionRaw != null && sessionRaw.trim().isNotEmpty) return;

    final peer = await fetchPeerBundle(peerRole: role, peerProfileId: profileId);
    final bundle = (peer['bundle'] as Map).cast<String, dynamic>();

    final registrationId = (bundle['registrationId'] as num).toInt();
    final identityKeyBytes = base64Decode((bundle['identityKey'] as String).trim());
    final signedPreKey = (bundle['signedPreKey'] as Map).cast<String, dynamic>();

    final signedPreKeyId = (signedPreKey['id'] as num).toInt();
    final signedPreKeyPublicBytes = base64Decode((signedPreKey['publicKey'] as String).trim());
    final signedPreKeySignature = base64Decode((signedPreKey['signature'] as String).trim());

    final preKeys = ((bundle['preKeys'] as List?) ?? const [])
        .map((e) => (e as Map).cast<String, dynamic>())
        .toList(growable: false);

    if (preKeys.isEmpty) {
      throw Exception('Peer has no preKeys published');
    }

    final pick = preKeys[DateTime.now().microsecondsSinceEpoch % preKeys.length];
    final preKeyId = (pick['id'] as num).toInt();
    final preKeyPublicBytes = base64Decode((pick['publicKey'] as String).trim());

    final identityKey = IdentityKey.fromBytes(identityKeyBytes, 0);
    final preKeyPublic = Curve.decodePoint(preKeyPublicBytes, 0);
    final signedPreKeyPublic = Curve.decodePoint(signedPreKeyPublicBytes, 0);

    final preKeyBundle = PreKeyBundle(
      registrationId,
      1,
      preKeyId,
      preKeyPublic,
      signedPreKeyId,
      signedPreKeyPublic,
      Uint8List.fromList(signedPreKeySignature),
      identityKey,
    );

    final store = await _buildLocalStore(scope);
    final address = SignalProtocolAddress('$role:$profileId', 1);
    final builder = SessionBuilder.fromSignalStore(store, address);
    await builder.processPreKeyBundle(preKeyBundle);

    final record = await store.loadSession(address);
    await _secure.write(key: _kSession(scope, role, profileId), value: base64Encode(record.serialize()));

    await _secure.write(
      key: _kTrustedIdentity(scope, role, profileId),
      value: base64Encode(identityKey.serialize()),
    );
  }

  Future<_SecureSignalStore> _buildLocalStore(String scope) async {
    final identityKeyPair = await _loadIdentityKeyPair(scope);
    final regId = await _loadRegistrationId(scope);
    final signedPreKey = await _loadSignedPreKey(scope);
    final preKeys = await _loadPreKeys(scope);

    return _SecureSignalStore(
      identityKeyPair: identityKeyPair,
      registrationId: regId,
      signedPreKeys: {signedPreKey.id: signedPreKey},
      preKeys: {for (final p in preKeys) p.id: p},
      secure: _secure,
      sessionKeyPrefix: '$scope.session.',
      trustedKeyPrefix: '$scope.trustedIdentity.',
    );
  }

  Future<String> encryptForPeer({
    required String peerRole,
    required String peerProfileId,
    required String plaintext,
    bool forcePreKey = false,
  }) async {
    final role = _nr(peerRole);
    final profileId = _np(peerProfileId);
    final scope = await _scope();

    if (forcePreKey) {
      try {
        await _secure.delete(key: _kSession(scope, role, profileId));
        await _secure.delete(key: _kTrustedIdentity(scope, role, profileId));
      } catch (_) {
      }
    }

    await _ensureSessionForPeer(peerRole: role, peerProfileId: profileId);

    final store = await _buildLocalStore(scope);
    final address = SignalProtocolAddress('$role:$profileId', 1);
    final cipher = SessionCipher.fromStore(store, address);

    final msg = await cipher.encrypt(Uint8List.fromList(utf8.encode(plaintext)));
    final serialized = msg.serialize();

    await _secure.write(
      key: _kSession(scope, role, profileId),
      value: base64Encode((await store.loadSession(address)).serialize()),
    );

    return base64Encode(serialized);
  }

  Future<String> decryptFromPeer({
    required String peerRole,
    required String peerProfileId,
    required String ciphertextB64,
  }) async {
    await ensureInitialized();

    final role = _nr(peerRole);
    final profileId = _np(peerProfileId);

    final scope = await _scope();

    Future<String> attempt() async {
      final store = await _buildLocalStore(scope);
      final address = SignalProtocolAddress('$role:$profileId', 1);
      final cipher = SessionCipher.fromStore(store, address);

      final raw = base64Decode(ciphertextB64);

      Uint8List plaintext;
      try {
        final preKeyMsg = PreKeySignalMessage(raw);
        plaintext = await cipher.decrypt(preKeyMsg);
      } catch (_) {
        final signalMsg = SignalMessage.fromSerialized(raw);
        plaintext = await cipher.decryptFromSignal(signalMsg);
      }

      await _secure.write(
        key: _kSession(scope, role, profileId),
        value: base64Encode((await store.loadSession(address)).serialize()),
      );

      return utf8.decode(plaintext);
    }

    try {
      return await attempt();
    } catch (_) {
      try {
        await _secure.delete(key: _kSession(scope, role, profileId));
        await _secure.delete(key: _kTrustedIdentity(scope, role, profileId));
      } catch (_) {
      }
      await _ensureSessionForPeer(peerRole: role, peerProfileId: profileId);
      return await attempt();
    }
  }
}

class _SecureSignalStore extends SignalProtocolStore {
  final FlutterSecureStorage secure;
  final String sessionKeyPrefix;
  final String trustedKeyPrefix;

  IdentityKeyPair _identityKeyPair;
  int _registrationId;
  final Map<int, PreKeyRecord> _preKeys;
  final Map<int, SignedPreKeyRecord> _signedPreKeys;

  final Map<String, SessionRecord> _sessions = {};
  final Map<String, IdentityKey> _trusted = {};

  _SecureSignalStore({
    required IdentityKeyPair identityKeyPair,
    required int registrationId,
    required Map<int, PreKeyRecord> preKeys,
    required Map<int, SignedPreKeyRecord> signedPreKeys,
    required this.secure,
    required this.sessionKeyPrefix,
    required this.trustedKeyPrefix,
  })  : _identityKeyPair = identityKeyPair,
        _registrationId = registrationId,
        _preKeys = preKeys,
        _signedPreKeys = signedPreKeys;

  String _sessionKey(SignalProtocolAddress address) =>
      '${sessionKeyPrefix}${address.getName()}.${address.getDeviceId()}';
  String _trustedKey(SignalProtocolAddress address) => '${trustedKeyPrefix}${address.getName()}';

  @override
  Future<bool> containsPreKey(int preKeyId) async => _preKeys.containsKey(preKeyId);

  @override
  Future<PreKeyRecord> loadPreKey(int preKeyId) async {
    final rec = _preKeys[preKeyId];
    if (rec == null) throw InvalidKeyIdException('Missing prekey $preKeyId');
    return rec;
  }

  @override
  Future<void> removePreKey(int preKeyId) async {
    _preKeys.remove(preKeyId);
  }

  @override
  Future<void> storePreKey(int preKeyId, PreKeyRecord record) async {
    _preKeys[preKeyId] = record;
  }

  @override
  Future<bool> containsSignedPreKey(int signedPreKeyId) async => _signedPreKeys.containsKey(signedPreKeyId);

  @override
  Future<SignedPreKeyRecord> loadSignedPreKey(int signedPreKeyId) async {
    final rec = _signedPreKeys[signedPreKeyId];
    if (rec == null) throw InvalidKeyIdException('Missing signed prekey $signedPreKeyId');
    return rec;
  }

  @override
  Future<List<SignedPreKeyRecord>> loadSignedPreKeys() async => _signedPreKeys.values.toList(growable: false);

  @override
  Future<void> removeSignedPreKey(int signedPreKeyId) async {
    _signedPreKeys.remove(signedPreKeyId);
  }

  @override
  Future<void> storeSignedPreKey(int signedPreKeyId, SignedPreKeyRecord record) async {
    _signedPreKeys[signedPreKeyId] = record;
  }

  @override
  Future<bool> containsSession(SignalProtocolAddress address) async {
    final key = _sessionKey(address);
    if (_sessions.containsKey(key)) return true;

    final raw = await secure.read(key: key);
    return raw != null && raw.trim().isNotEmpty;
  }

  @override
  Future<SessionRecord> loadSession(SignalProtocolAddress address) async {
    final key = _sessionKey(address);
    final cached = _sessions[key];
    if (cached != null) return cached;

    final raw = await secure.read(key: key);
    if (raw == null || raw.trim().isEmpty) {
      final fresh = SessionRecord();
      _sessions[key] = fresh;
      return fresh;
    }

    final record = SessionRecord.fromSerialized(base64Decode(raw));
    _sessions[key] = record;
    return record;
  }

  @override
  Future<void> storeSession(SignalProtocolAddress address, SessionRecord record) async {
    final key = _sessionKey(address);
    _sessions[key] = record;
    await secure.write(key: key, value: base64Encode(record.serialize()));
  }

  @override
  Future<void> deleteSession(SignalProtocolAddress address) async {
    final key = _sessionKey(address);
    _sessions.remove(key);
    await secure.delete(key: key);
  }

  @override
  Future<void> deleteAllSessions(String name) async {
    final prefix = '${sessionKeyPrefix}$name.';
    final all = await secure.readAll();
    final toDelete = all.keys.where((k) => k.startsWith(prefix)).toList(growable: false);
    for (final k in toDelete) {
      await secure.delete(key: k);
    }
  }

  @override
  Future<List<int>> getSubDeviceSessions(String name) async => <int>[];

  @override
  Future<IdentityKey> getIdentity(SignalProtocolAddress address) async {
    final key = _trustedKey(address);
    final cached = _trusted[key];
    if (cached != null) return cached;

    final raw = await secure.read(key: key);
    if (raw == null || raw.trim().isEmpty) {
      return _identityKeyPair.getPublicKey();
    }

    final ik = IdentityKey.fromBytes(base64Decode(raw), 0);
    _trusted[key] = ik;
    return ik;
  }

  @override
  Future<IdentityKeyPair> getIdentityKeyPair() async => _identityKeyPair;

  @override
  Future<int> getLocalRegistrationId() async => _registrationId;

  @override
  Future<bool> isTrustedIdentity(
    SignalProtocolAddress address,
    IdentityKey? identityKey,
    Direction direction,
  ) async {
    if (identityKey == null) return true;
    final key = _trustedKey(address);
    final raw = await secure.read(key: key);
    if (raw == null || raw.trim().isEmpty) return true;

    final stored = base64Decode(raw);
    return base64Encode(stored) == base64Encode(identityKey.serialize());
  }

  @override
  Future<bool> saveIdentity(SignalProtocolAddress address, IdentityKey? identityKey) async {
    if (identityKey == null) return false;
    final key = _trustedKey(address);
    await secure.write(key: key, value: base64Encode(identityKey.serialize()));
    _trusted[key] = identityKey;
    return true;
  }
}
