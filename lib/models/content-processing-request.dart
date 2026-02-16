import 'dart:convert';

ContentProcessRequest processContentRequestFromJson(String str) => ContentProcessRequest.fromJson(json.decode(str));

String processContentRequestToJson(ContentProcessRequest data) => json.encode(data.toJson());

class ContentProcessRequest {
  final String? sourceUrl;
  final String? gcsFileUri;
  final String? gcsFileMimeType;
  final String? personalMessage;

  ContentProcessRequest({
    this.sourceUrl,
    this.gcsFileUri,
    this.gcsFileMimeType,
    this.personalMessage,
  });

  factory ContentProcessRequest.fromJson(Map<String, dynamic> json) => ContentProcessRequest(
        sourceUrl: json["sourceUrl"],
        gcsFileUri: json["gcsFileUri"],
        gcsFileMimeType: json["gcsFileMimeType"],
        personalMessage: json["personalMessage"],
      );

  Map<String, dynamic> toJson() => {
        "sourceUrl": sourceUrl,
        "gcsFileUri": gcsFileUri,
        "gcsFileMimeType": gcsFileMimeType,
        "personalMessage": personalMessage,
      };
}
