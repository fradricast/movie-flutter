import 'dart:convert';

class ApiResponse {
  final bool success;
  final String message;
  final dynamic data;

  ApiResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory ApiResponse.fromMap(Map<String, dynamic> map) {
    String msg = (map["status_message"] ?? map["message"] ?? "").toString();
    if (map["errors"] != null && map["errors"] is List) {
      final errors = map["errors"] as List;
      if (errors.isNotEmpty) {
        final firstError = errors.first;
        if (firstError is Map && firstError["message"] != null) {
          msg = firstError["message"].toString();
        }
      }
    }
    if (map.containsKey("success")) {
      final isSuccess = map["success"] == true;
      return ApiResponse(
        success: isSuccess,
        message: msg,
        data: map.containsKey("data") ? map["data"] : map,
      );
    }

    return ApiResponse(
      success: true,
      message: msg,
      data: map,
    );
  }

  static ApiResponse fromDynamic(dynamic raw) {
    if (raw is Map<String, dynamic>) {
      return ApiResponse.fromMap(raw);
    }
    throw const FormatException('Unexpected response payload format.');
  }

  factory ApiResponse.fromJson(String source) =>
      ApiResponse.fromMap(jsonDecode(source));

  Map<String, dynamic> toMap() => {
        "success": success,
        "message": message,
        "data": data,
      };

  String toJson() => jsonEncode(toMap());
}
