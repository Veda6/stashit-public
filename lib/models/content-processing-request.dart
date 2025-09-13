import 'dart:convert';

ContentProcessingRequest processContentRequestFromJson(String str) => ContentProcessingRequest.fromJson(json.decode(str));

String processContentRequestToJson(ContentProcessingRequest data) => json.encode(data.toJson());

class ContentProcessingRequest {
  final String? sourceUrl;
  final String? url;
  final String? gcsFileUri;
  final String? mimeType;
  final String? gsObjectName;

  ContentProcessingRequest({this.sourceUrl, this.url, this.gcsFileUri, this.mimeType, this.gsObjectName});

  factory ContentProcessingRequest.fromJson(Map<String, dynamic> json) => ContentProcessingRequest(
        sourceUrl: json["sourceUrl"],
        url: json["url"],
        gcsFileUri: json["gcsFileUri"],
        mimeType: json["mimeType"],
        gsObjectName: json["gsObjectName"],
      );

  Map<String, dynamic> toJson() => {"sourceUrl": sourceUrl, "url": url, "gcsFileUri": gcsFileUri, "mimeType": mimeType, "gsObjectName": gsObjectName};
}
