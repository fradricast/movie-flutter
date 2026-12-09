class BadResponse implements Exception {
  final String? responseCode;
  final String? message;

  BadResponse({
    required this.responseCode,
    required this.message,
  });

  factory BadResponse.fromJson(Map<String, dynamic> json) => BadResponse(
    responseCode: (json['status_code'] ?? json['ERROR_CODE'])?.toString(),
    message: (json['status_message'] ?? json['message'])?.toString(),
  );

  Map<String, dynamic> toJson() => {
    "ERROR_CODE": responseCode,
    "message": message,
  };

  @override
  String toString() => message ?? "";
}

class ApiConfigurationException implements Exception {
  final String message;

  const ApiConfigurationException([
    this.message =
        'TMDB API token is missing or invalid. Add your TMDB Read Access Token or API key in .env and regenerate env.g.dart.',
  ]);

  @override
  String toString() => message;
}
