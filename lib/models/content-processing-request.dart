import 'dart:convert';

ContentProcessRequest processContentRequestFromJson(String str) => ContentProcessRequest.fromJson(json.decode(str));

String processContentRequestToJson(ContentProcessRequest data) => json.encode(data.toJson());

class ContentProcessRequest {
  final String? sourceUrl;
  final String? gcsFileUri;
  final String? gcsFileMimeType;
  final String? personalMessage;
  final String? processingLevel;      // NONE, QUICK, FULL, SUMMARIZE
  final List<String>? userCategories; // User's personal collection tags

  ContentProcessRequest({
    this.sourceUrl,
    this.gcsFileUri,
    this.gcsFileMimeType,
    this.personalMessage,
    this.processingLevel,
    this.userCategories,
  });

  factory ContentProcessRequest.fromJson(Map<String, dynamic> json) => ContentProcessRequest(
        sourceUrl: json["sourceUrl"],
        gcsFileUri: json["gcsFileUri"],
        gcsFileMimeType: json["gcsFileMimeType"],
        personalMessage: json["personalMessage"],
        processingLevel: json["processingLevel"],
        userCategories: json["userCategories"] != null
            ? List<String>.from(json["userCategories"])
            : null,
      );

  Map<String, dynamic> toJson() => {
        "sourceUrl": sourceUrl,
        "gcsFileUri": gcsFileUri,
        "gcsFileMimeType": gcsFileMimeType,
        "personalMessage": personalMessage,
        "processingLevel": processingLevel,
        "userCategories": userCategories,
      };
}
