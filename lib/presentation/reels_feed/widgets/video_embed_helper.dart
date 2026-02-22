// lib/presentation/reels_feed/widgets/video_embed_helper.dart

/// Detects video platform and generates embeddable HTML for InAppWebView.
class VideoEmbedHelper {
  /// Supported platforms
  static const _youtubeHosts = ['youtube.com', 'www.youtube.com', 'youtu.be', 'm.youtube.com', 'youtube.com'];
  static const _instagramHosts = ['instagram.com', 'www.instagram.com'];
  static const _facebookHosts = ['facebook.com', 'www.facebook.com', 'fb.watch', 'm.facebook.com'];
  static const _twitterHosts = ['twitter.com', 'www.twitter.com', 'x.com', 'www.x.com'];
  static const _tiktokHosts = ['tiktok.com', 'www.tiktok.com', 'vm.tiktok.com'];

  static VideoPlatform detectPlatform(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return VideoPlatform.unknown;

    final host = uri.host.toLowerCase();
    if (_youtubeHosts.any((h) => host.contains(h))) return VideoPlatform.youtube;
    if (_instagramHosts.any((h) => host.contains(h))) return VideoPlatform.instagram;
    if (_facebookHosts.any((h) => host.contains(h))) return VideoPlatform.facebook;
    if (_twitterHosts.any((h) => host.contains(h))) return VideoPlatform.twitter;
    if (_tiktokHosts.any((h) => host.contains(h))) return VideoPlatform.tiktok;
    return VideoPlatform.unknown;
  }

  static String? extractYoutubeVideoId(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;

    // youtu.be/VIDEO_ID
    if (uri.host.contains('youtu.be')) {
      return uri.pathSegments.isNotEmpty ? uri.pathSegments.first : null;
    }
    // youtube.com/watch?v=VIDEO_ID
    if (uri.queryParameters.containsKey('v')) {
      return uri.queryParameters['v'];
    }
    // youtube.com/shorts/VIDEO_ID or youtube.com/embed/VIDEO_ID
    if (uri.pathSegments.length >= 2 &&
        (uri.pathSegments[0] == 'shorts' || uri.pathSegments[0] == 'embed')) {
      return uri.pathSegments[1];
    }
    return null;
  }

  /// Generate full-screen embed HTML for any platform.
  /// The HTML is styled to fill the WebView with black background, no scrollbars.
  static String generateEmbedHtml(String videoUrl) {
    final platform = detectPlatform(videoUrl);

    switch (platform) {
      case VideoPlatform.youtube:
        return _youtubeEmbedHtml(videoUrl);
      case VideoPlatform.instagram:
        return _instagramEmbedHtml(videoUrl);
      case VideoPlatform.facebook:
        return _facebookEmbedHtml(videoUrl);
      case VideoPlatform.twitter:
        return _twitterEmbedHtml(videoUrl);
      case VideoPlatform.tiktok:
        return _tiktokEmbedHtml(videoUrl);
      case VideoPlatform.unknown:
        return _fallbackEmbedHtml(videoUrl);
    }
  }

  static String _wrapHtml(String body) {
    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body { width: 100%; height: 100%; background: #000; overflow: hidden; }
    .container { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; position: relative; }
    iframe { border: none; }
  </style>
</head>
<body>
  <div class="container">
    $body
  </div>
</body>
</html>
''';
  }

  static String _youtubeEmbedHtml(String url) {
    // YouTube videos are loaded directly via URL in ReelVideoPlayer.
    // This is only called as a fallback if video ID extraction fails.
    final videoId = extractYoutubeVideoId(url);
    if (videoId == null) return _fallbackEmbedHtml(url);
    return _fallbackEmbedHtml('https://www.youtube.com/embed/$videoId?autoplay=1&mute=1&playsinline=1');
  }

  static String _instagramEmbedHtml(String url) {
    // Instagram embeds: append /embed to the reel URL
    final embedUrl = url.endsWith('/') ? '${url}embed/' : '$url/embed/';
    return _wrapHtml('''
    <iframe 
      width="100%" 
      height="100%" 
      src="$embedUrl"
      allowfullscreen
      style="position:absolute;top:0;left:0;width:100%;height:100%;">
    </iframe>
    ''');
  }

  static String _facebookEmbedHtml(String url) {
    final encodedUrl = Uri.encodeComponent(url);
    return _wrapHtml('''
    <iframe 
      width="100%" 
      height="100%" 
      src="https://www.facebook.com/plugins/video.php?href=$encodedUrl&show_text=false&autoplay=true&mute=true"
      allow="autoplay; encrypted-media"
      allowfullscreen
      style="position:absolute;top:0;left:0;width:100%;height:100%;">
    </iframe>
    ''');
  }

  static String _twitterEmbedHtml(String url) {
    // Twitter/X doesn't have a clean iframe embed, use a webview with the tweet URL
    return _wrapHtml('''
    <blockquote class="twitter-tweet" data-media-max-width="100%">
      <a href="$url"></a>
    </blockquote>
    <script async src="https://platform.twitter.com/widgets.js" charset="utf-8"></script>
    ''');
  }

  static String _tiktokEmbedHtml(String url) {
    return _wrapHtml('''
    <iframe 
      width="100%" 
      height="100%" 
      src="https://www.tiktok.com/embed/v2/?url=$url"
      allow="autoplay; encrypted-media"
      allowfullscreen
      style="position:absolute;top:0;left:0;width:100%;height:100%;">
    </iframe>
    ''');
  }

  static String _fallbackEmbedHtml(String url) {
    return _wrapHtml('''
    <iframe 
      width="100%" 
      height="100%" 
      src="$url"
      allow="autoplay; encrypted-media"
      allowfullscreen
      style="position:absolute;top:0;left:0;width:100%;height:100%;">
    </iframe>
    ''');
  }

  /// Get platform display name
  static String getPlatformName(String url) {
    switch (detectPlatform(url)) {
      case VideoPlatform.youtube:
        return 'YouTube';
      case VideoPlatform.instagram:
        return 'Instagram';
      case VideoPlatform.facebook:
        return 'Facebook';
      case VideoPlatform.twitter:
        return 'X (Twitter)';
      case VideoPlatform.tiktok:
        return 'TikTok';
      case VideoPlatform.unknown:
        return 'Video';
    }
  }

  /// Get platform icon emoji
  static String getPlatformIcon(String url) {
    switch (detectPlatform(url)) {
      case VideoPlatform.youtube:
        return '▶️';
      case VideoPlatform.instagram:
        return '📸';
      case VideoPlatform.facebook:
        return '📘';
      case VideoPlatform.twitter:
        return '🐦';
      case VideoPlatform.tiktok:
        return '🎵';
      case VideoPlatform.unknown:
        return '🎬';
    }
  }
}

enum VideoPlatform {
  youtube,
  instagram,
  facebook,
  twitter,
  tiktok,
  unknown,
}



