import 'dart:convert';

GcpSignedUrlResponse gcpSignedUrlResponseFromJson(String str) => GcpSignedUrlResponse.fromJson(json.decode(str));

String gcpSignedUrlResponseToJson(GcpSignedUrlResponse data) => json.encode(data.toJson());

class GcpSignedUrlResponse {
  final String uploadUrl;
  final String objectName;

  GcpSignedUrlResponse({
    required this.uploadUrl,
    required this.objectName,
  });

  factory GcpSignedUrlResponse.fromJson(Map<String, dynamic> json) => GcpSignedUrlResponse(
        uploadUrl: json["uploadUrl"],
        objectName: json["objectName"],
      );

  Map<String, dynamic> toJson() => {
        "uploadUrl": uploadUrl,
        "objectName": objectName,
      };
}
