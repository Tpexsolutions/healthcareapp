import 'package:dio/dio.dart';
import 'package:tpex_healthcare/core/constants/api_endpoints.dart';
import 'package:tpex_healthcare/data/datasources/remote/api_client.dart';
import 'package:tpex_healthcare/services/storage_service.dart';

class PaymentService {
  final ApiClient _apiClient = ApiClient();

  Future<Map<String, dynamic>> createOrderForAppointment({
    required String appointmentId,
  }) async {
    final token = await StorageService.getAuthToken();
    if (token == null || token.trim().isEmpty) {
      throw Exception('Unauthorized. Please login again.');
    }

    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.paymentCreateOrderForAppointment(appointmentId),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      throw Exception(response.data['message'] ?? 'Failed to create payment order');
    } on DioException catch (e) {
      String errorMessage = 'Failed to create payment order';
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      throw Exception(errorMessage);
    }
  }

  Future<Map<String, dynamic>> verifyPaymentForAppointment({
    required String appointmentId,
    required String razorpayOrderId,
    required String razorpayPaymentId,
    required String razorpaySignature,
  }) async {
    final token = await StorageService.getAuthToken();
    if (token == null || token.trim().isEmpty) {
      throw Exception('Unauthorized. Please login again.');
    }

    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.paymentVerifyForAppointment(appointmentId),
        data: {
          'razorpay_order_id': razorpayOrderId,
          'razorpay_payment_id': razorpayPaymentId,
          'razorpay_signature': razorpaySignature,
        },
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return Map<String, dynamic>.from(response.data as Map);
      }

      throw Exception(response.data['message'] ?? 'Payment verification failed');
    } on DioException catch (e) {
      String errorMessage = 'Payment verification failed';
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      throw Exception(errorMessage);
    }
  }

  Future<void> failPaymentForAppointment({
    required String appointmentId,
  }) async {
    final token = await StorageService.getAuthToken();
    if (token == null || token.trim().isEmpty) {
      throw Exception('Unauthorized. Please login again.');
    }

    try {
      final response = await _apiClient.dio.post(
        ApiEndpoints.paymentFailForAppointment(appointmentId),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      if (response.statusCode == 200 && response.data['success'] == true) {
        return;
      }

      throw Exception(response.data['message'] ?? 'Failed to update payment status');
    } on DioException catch (e) {
      String errorMessage = 'Failed to update payment status';
      if (e.response != null) {
        errorMessage = e.response?.data['message'] ?? errorMessage;
      } else if (e.message != null) {
        errorMessage = e.message!;
      }
      throw Exception(errorMessage);
    }
  }
}
