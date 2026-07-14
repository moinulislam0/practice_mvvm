import 'package:dio/dio.dart';

class ErrorHandle {
  static String handleDioError(DioException e) {
    final responseData = e.response?.data;
    final serverMessage = _extractMessage(responseData);
    final statusCode = e.response?.statusCode;

    switch (e.type) {
      case DioExceptionType.badCertificate:
        return "Bad certificate. Please try again.";
      
      case DioExceptionType.badResponse:
        // Priority 1: If server sent a specific error message, show it
        if (serverMessage != null && serverMessage.isNotEmpty) {
          return serverMessage;
        }
        
        // Priority 2: Handle based on Status Codes
        if (statusCode != null) {
          if (statusCode >= 500) {
            return "Server error. Please try again later.";
          }
          if (statusCode == 404) {
            return "Resource not found.";
          }
          if (statusCode == 401 || statusCode == 403) {
            return "You are not authorized to access this data.";
          }
          if (statusCode == 400) {
            return "Invalid request sent to server.";
          }
        }
        return "Something went wrong. Please try again.";

      case DioExceptionType.cancel:
        return "Request was cancelled.";

      case DioExceptionType.connectionError:
        return "Connection error. Please check your internet.";

      case DioExceptionType.connectionTimeout:
        return "Connection timeout. Please try again.";

      case DioExceptionType.receiveTimeout:
        return "Receive timeout. Please try again.";

      case DioExceptionType.sendTimeout:
        return "Send timeout. Please try again.";

      case DioExceptionType.unknown:
        // Handles cases like SocketException (No Internet)
        if (e.message != null && e.message!.contains('SocketException')) {
          return "No internet connection.";
        }
        return serverMessage ?? "Unknown error occurred. Please try again.";
      
      default:
        return "An unexpected error occurred.";
    }
  }

  static String? _extractMessage(dynamic data) {
    if (data == null) return null;

    if (data is Map) {
      // Check common API error keys
      final possibleKeys = ['message', 'msg', 'error', 'detail'];
      for (var key in possibleKeys) {
        if (data[key] != null && data[key].toString().isNotEmpty) {
          return data[key].toString();
        }
      }

      // Handle Validation Errors (often returned as a list in an 'errors' key)
      if (data['errors'] != null) {
        final errors = data['errors'];
        if (errors is Map && errors.isNotEmpty) {
          return errors.values.first is List 
              ? errors.values.first.first.toString() 
              : errors.values.first.toString();
        }
        if (errors is String) return errors;
      }
    }

    if (data is String && data.isNotEmpty) {
      return data;
    }

    return null;
  }

  static String formatErrorMessage(Object error) {
    if (error is DioException) {
      return handleDioError(error);
    }

    final rawMessage = error.toString().trim();

    // Remove the "Exception: " prefix from standard Dart exceptions
    if (rawMessage.startsWith('Exception: ')) {
      return rawMessage.replaceFirst('Exception: ', '').trim();
    }

    // Handle internal programming errors silently or with a generic message
    if (rawMessage.toLowerCase().contains('type') && rawMessage.toLowerCase().contains('not a subtype of')) {
      return "Data processing error. Please contact support.";
    }

    if (rawMessage.toLowerCase().contains('failed to load') ||
        rawMessage.toLowerCase().contains('server error')) {
      return "Data could not be loaded.";
    }

    return rawMessage.isEmpty ? "An unknown error occurred" : rawMessage;
  }
}