// lib/presentation/reels_feed/widgets/video_embed_helper.dart

/// Detects video platform and generates embeddable HTML for InAppWebView.
class VideoEmbedHelper {
  /// Supported platforms
  static const _youtubeHosts = [
    'youtube.com',
    'www.youtube.com',
    'youtu.be',
    'm.youtube.com',
  ];
  static const _instagramHosts = ['instagram.com', 'www.instagram.com'];
  static const _facebookHosts = [
    'facebook.com',
    'www.facebook.com',
    'fb.watch',
    'm.facebook.com',
  ];
  static const _twitterHosts = [
    'twitter.com',
    'www.twitter.com',
    'x.com',
    'www.x.com',
  ];
  static const _tiktokHosts = [
    'tiktok.com',
    'www.tiktok.com',
    'vm.tiktok.com',
    'vt.tiktok.com',
  ];

  static VideoPlatform detectPlatform(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return VideoPlatform.unknown;

    final host = uri.host.toLowerCase();
    if (_youtubeHosts.any((h) => host.contains(h))) return VideoPlatform.youtube;
    if (_instagramHosts.any((h) => host.contains(h))) {
      return VideoPlatform.instagram;
    }
    if (_facebookHosts.any((h) => host.contains(h))) {
      return VideoPlatform.facebook;
    }
    if (_twitterHosts.any((h) => host.contains(h))) {
      return VideoPlatform.twitter;
    }
    if (_tiktokHosts.any((h) => host.contains(h))) {
      return VideoPlatform.tiktok;
    }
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
        return generateYoutubeEmbedHtml(videoUrl);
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
  <meta name="referrer" content="strict-origin-when-cross-origin">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body { width: 100%; height: 100%; background: #000; overflow: hidden; }
    .container { width: 100%; height: 100%; display: flex; align-items: center; justify-content: center; position: relative; }
    iframe { border: none; }
  </style>
  <script>
    // Suppress all console output to prevent bridge spam
    console.log = function(){};
    console.warn = function(){};
    console.info = function(){};
    console.debug = function(){};
  </script>
</head>
<body>
  <div class="container">
    $body
  </div>
</body>
</html>
''';
  }

  /// YouTube embed HTML — uses youtube-nocookie.com iframe with proper referrer
  /// policy. Primary YouTube playback is handled in ReelVideoPlayer directly.
  /// This fallback is only used when going through generateEmbedHtml().
  static String generateYoutubeEmbedHtml(String url) {
    final videoId = extractYoutubeVideoId(url);
    if (videoId == null) return _fallbackEmbedHtml(url);

    const origin = 'https://saveitai.app';
    final embedUrl =
        'https://www.youtube-nocookie.com/embed/$videoId'
        '?autoplay=1&mute=1&playsinline=1&controls=0'
        '&rel=0&modestbranding=1&showinfo=0&fs=0'
        '&iv_load_policy=3&disablekb=1'
        '&loop=1&playlist=$videoId'
        '&enablejsapi=1'
        '&origin=${Uri.encodeComponent(origin)}'
        '&widget_referrer=${Uri.encodeComponent(origin)}';

    return _wrapHtml('''
    <iframe 
      width="100%" 
      height="100%" 
      src="$embedUrl"
      referrerpolicy="strict-origin-when-cross-origin"
      allow="autoplay; encrypted-media; accelerometer; gyroscope; picture-in-picture"
      allowfullscreen
      style="position:absolute;top:0;left:0;width:100%;height:100%;">
    </iframe>
    ''');
  }

  static String _instagramEmbedHtml(String url) {
    // Instagram embeds: append /embed to the reel URL
    final embedUrl = url.endsWith('/') ? '${url}embed/' : '$url/embed/';
    return _wrapHtml('''
    <iframe 
      width="100%" 
      height="100%" 
      src="$embedUrl"
      allow="autoplay; encrypted-media"
      allowfullscreen
      style="position:absolute;top:0;left:0;width:100%;height:100%;">
    </iframe>
    ''');
  }

  static String _facebookEmbedHtml(String url) {
    // Use Facebook's Video Plugin for public videos
    return _wrapHtml('''
    <div id="fb-root"></div>
    <script async defer crossorigin="anonymous" 
      src="https://connect.facebook.net/en_US/sdk.js#xfbml=1&version=v18.0"></script>
    <div class="fb-video" data-href="$url" data-width="auto" data-show-text="false"
         data-autoplay="true" data-allowfullscreen="true"
         style="width:100%;height:100%;">
    </div>
    <style>
      .fb-video, .fb-video > span, .fb-video > span > iframe {
        width: 100vw !important; height: 100vh !important;
      }
    </style>
    ''');
  }

  static String _twitterEmbedHtml(String url) {
    return _wrapHtml('''
    <blockquote class="twitter-tweet" data-media-max-width="100%">
      <a href="$url"></a>
    </blockquote>
    <script async src="https://platform.twitter.com/widgets.js" charset="utf-8"></script>
    ''');
  }

  static String _tiktokEmbedHtml(String url) {
    // Extract video ID from full TikTok URLs (e.g. tiktok.com/@user/video/7582817760699354388)
    String? videoId;
    final uri = Uri.tryParse(url);
    if (uri != null) {
      final segments = uri.pathSegments;
      final videoIdx = segments.indexOf('video');
      if (videoIdx >= 0 && videoIdx + 1 < segments.length) {
        videoId = segments[videoIdx + 1].split('?').first;
      }
    }

    if (videoId != null) {
      // Use TikTok's official embed with video ID (most reliable)
      return _wrapHtml('''
      <blockquote class="tiktok-embed" cite="$url" data-video-id="$videoId"
        style="max-width:100%;min-width:100%;">
      </blockquote>
      <script async src="https://www.tiktok.com/embed.js"></script>
      <style>
        .tiktok-embed { max-width: 100% !important; min-width: 100% !important; }
        .tiktok-embed iframe { width: 100% !important; height: 100vh !important; }
      </style>
      ''');
    }

    // Fallback for short URLs (vt.tiktok.com, vm.tiktok.com) — use blockquote with cite
    return _wrapHtml('''
    <blockquote class="tiktok-embed" cite="$url"
      style="max-width:100%;min-width:100%;">
      <a href="$url"></a>
    </blockquote>
    <script async src="https://www.tiktok.com/embed.js"></script>
    <style>
      .tiktok-embed { max-width: 100% !important; min-width: 100% !important; }
      .tiktok-embed iframe { width: 100% !important; height: 100vh !important; }
    </style>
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


