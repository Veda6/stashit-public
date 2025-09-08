class UrlAccessibilityResponse {
  final String platform;
  final bool isPublic;
  final String url;
  final String? downloadUrl;
  final String? contentType;

  UrlAccessibilityResponse({
    required this.platform,
    required this.isPublic,
    required this.url,
    this.downloadUrl,
    this.contentType,
  });

  factory UrlAccessibilityResponse.fromJson(Map<String, dynamic> json) {
    return UrlAccessibilityResponse(
      platform: json['platform'],
      isPublic: json['public'],
      url: json['url'],
      downloadUrl: json['downloadUrl'],
      contentType: json['contentType'],
    );
  }
}
