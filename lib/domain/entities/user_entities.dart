/// lib\domain\entities\user_entities.dart
///
/// Auto-generated documentation comments.
import 'package:equatable/equatable.dart';

// user_entities.dart
//
// Domain entities representing users and their roles.
//
// The base class is User, and role-specific variants extend it:
// - Admin
// - Doctor
// - Patient
//
// Each role sets a fixed userType string ("admin" / "doctor" / "patient").

class User extends Equatable {
  final int? id;
  final String email;
  final String? phone;
  final String userType;
  final DateTime? emailVerifiedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  /// User.
  const User({
    this.id,
    required this.email,
    this.phone,
    required this.userType,
    this.emailVerifiedAt,
    this.createdAt,
    this.updatedAt,
  });

  @override
  List<Object?> get props => [id, email, phone, userType];
}

/// Admin.
class Admin extends User {
  final String name;
  final String? profileImage;

  /// Admin.
  const Admin({
    required int id,
    required String email,
    required this.name,
    this.profileImage,
    String? phone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super(
          id: id,
          email: email,
          phone: phone,
          userType: 'admin',
          createdAt: createdAt,
          updatedAt: updatedAt,
        );
}

/// Doctor.
class Doctor extends User {
  final String firstName;
  final String? middleName;
  final String lastName;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? profileImage;
  final String? bio;
  final bool isVerified;
  final double? consultationFee;
  final double? rating;
  final int? experienceYears;

  /// Doctor.
  const Doctor({
    required int id,
    required String email,
    required this.firstName,
    this.middleName,
    required this.lastName,
    this.dateOfBirth,
    this.gender,
    this.profileImage,
    this.bio,
    this.isVerified = false,
    this.consultationFee,
    this.rating,
    this.experienceYears,
    String? phone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super(
          id: id,
          email: email,
          phone: phone,
          userType: 'doctor',
          createdAt: createdAt,
          updatedAt: updatedAt,
        );
}

/// Patient.
class Patient extends User {
  final String firstName;
  final String? middleName;
  final String lastName;
  final DateTime? dateOfBirth;
  final String? gender;
  final String? bloodGroup;
  final String? profileImage;
  final String? address;
  final int? cityId;
  final int? stateId;
  final int? countryId;
  final String? pincode;

  /// Patient.
  const Patient({
    required int id,
    required String email,
    required this.firstName,
    this.middleName,
    required this.lastName,
    this.dateOfBirth,
    this.gender,
    this.bloodGroup,
    this.profileImage,
    this.address,
    this.cityId,
    this.stateId,
    this.countryId,
    this.pincode,
    String? phone,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super(
          id: id,
          email: email,
          phone: phone,
          userType: 'patient',
          createdAt: createdAt,
          updatedAt: updatedAt,
        );
}
