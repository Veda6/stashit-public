// lib/presentation/reels_feed/widgets/reel_video_player.dart

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import 'package:sizer/sizer.dart';
import 'package:video_player/video_player.dart';
import '../../../services/api_service.dart';
import './s_loading_animation.dart';
import './video_embed_helper.dart';

/// Player mode determines which rendering strategy to use.
enum _PlayerMode { loading, nativeVideo, webViewEmbed, error }

class ReelVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final bool isActive;
  final String? thumbnailUrl;
  final String contentId;

  const ReelVideoPlayer({
    super.key,
    required this.videoUrl,
    required this.isActive,
    required this.contentId,
    this.thumbnailUrl,
  });

  @override
  State<ReelVideoPlayer> createState() => _ReelVideoPlayerState();
}

class _ReelVideoPlayerState extends State<ReelVideoPlayer> {
  // Native video player (for CDN stream URLs — non-YouTube)
  VideoPlayerController? _videoController;
  bool _videoInitialized = false;

  // WebView player (for YouTube embeds + fallbacks)
  InAppWebViewController? _webViewController;

  _PlayerMode _mode = _PlayerMode.loading;
  bool _isMuted = false;
  String? _errorMessage;
  bool _hasRetried = false; // Track if we've already retried with a fresh URL

  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _initPlayer();
  }

  @override
  void didUpdateWidget(covariant ReelVideoPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive && !widget.isActive) {
      _pauseVideo();
    } else if (!oldWidget.isActive && widget.isActive) {
      _resumeVideo();
    }
  }

  @override
  void dispose() {
    _videoController?.dispose();
    super.dispose();
  }

  /// Initialize the player with platform-aware routing:
  /// - YouTube → WebView embed (no backend call)
  /// - Others → Try CDN stream URL from backend, fall back to WebView embed
  Future<void> _initPlayer() async {
    final platform = VideoEmbedHelper.detectPlatform(widget.videoUrl);

    // YouTube: always use WebView embed — no yt-dlp needed
    if (platform == VideoPlatform.youtube) {
      if (mounted) setState(() => _mode = _PlayerMode.webViewEmbed);
      return;
    }

    // All other platforms (TikTok, Facebook, Instagram, etc.): try native playback
    await _tryNativePlayback(refresh: false);
  }

  /// Try to play using native video player with a stream URL from the backend.
  /// If [refresh] is true, tells backend to bypass cache and fetch a fresh URL.
  Future<void> _tryNativePlayback({required bool refresh}) async {
    try {
      final streamData = await _apiService.getStreamUrl(widget.contentId, refresh: refresh);
      final useEmbed = streamData?['useEmbed'] == true;
      final playUrl = streamData?['streamUrl'] as String?;

      if (useEmbed || playUrl == null || playUrl.isEmpty) {
        // Backend says use embed, or no stream URL available
        if (mounted) setState(() => _mode = _PlayerMode.webViewEmbed);
        return;
      }

      // Extract HTTP headers for CDN URL
      final Map<String, String> httpHeaders = {};
      if (streamData?['httpHeaders'] != null) {
        final headersData = streamData!['httpHeaders'] as Map<String, dynamic>;
        headersData.forEach((key, value) {
          if (value != null) httpHeaders[key] = value.toString();
        });
      }

      // Try native video player with CDN stream URL
      final controller = VideoPlayerController.networkUrl(
        Uri.parse(playUrl),
        httpHeaders: httpHeaders,
      );
      await controller.initialize();

      if (!mounted) {
        controller.dispose();
        return;
      }

      controller.setLooping(true);
      controller.setVolume(1.0);
      if (widget.isActive) controller.play();

      setState(() {
        _videoController = controller;
        _videoInitialized = true;
        _mode = _PlayerMode.nativeVideo;
        _isMuted = false;
      });
    } catch (e) {
      // CDN stream failed (403, timeout, expired URL, etc.)
      debugPrint('Native player failed (refresh=$refresh): $e');

      // Retry once with a fresh (non-cached) URL
      if (!_hasRetried) {
        _hasRetried = true;
        _videoController?.dispose();
        _videoController = null;
        _videoInitialized = false;
        await _tryNativePlayback(refresh: true);
        return;
      }

      // Both attempts failed — fall back to WebView embed
      if (mounted) setState(() => _mode = _PlayerMode.webViewEmbed);
    }
  }

  void _pauseVideo() {
    if (_mode == _PlayerMode.nativeVideo) {
      _videoController?.pause();
    } else if (_mode == _PlayerMode.webViewEmbed) {
      _webViewController?.evaluateJavascript(source: '''
        var videos = document.querySelectorAll('video');
        videos.forEach(function(v) { v.pause(); });
      ''');
    }
  }

  void _resumeVideo() {
    if (_mode == _PlayerMode.nativeVideo) {
      _videoController?.play();
    } else if (_mode == _PlayerMode.webViewEmbed) {
      _webViewController?.evaluateJavascript(source: '''
        var videos = document.querySelectorAll('video');
        videos.forEach(function(v) {
          v.play().catch(function() {});
        });
      ''');
    }
  }

  void _toggleMute() {
    setState(() => _isMuted = !_isMuted);
    if (_mode == _PlayerMode.nativeVideo) {
      _videoController?.setVolume(_isMuted ? 0.0 : 1.0);
    } else if (_mode == _PlayerMode.webViewEmbed) {
      _webViewController?.evaluateJavascript(source: '''
        var videos = document.querySelectorAll('video');
        videos.forEach(function(v) { v.muted = $_isMuted; });
      ''');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Black background
        Container(color: Colors.black, width: double.infinity, height: double.infinity),

        // Main content based on mode
        if (_mode == _PlayerMode.error)
          _buildErrorState()
        else if (_mode == _PlayerMode.nativeVideo && _videoInitialized && _videoController != null)
          _buildNativePlayer()
        else if (_mode == _PlayerMode.webViewEmbed)
          _buildWebViewPlayer()
        else
          const SizedBox.shrink(),

        // Loading overlay (only for initial loading mode)
        if (_mode == _PlayerMode.loading) _buildLoadingState(),

        // Mute button — styled and positioned to match Notes button below
        if (_mode == _PlayerMode.nativeVideo || _mode == _PlayerMode.webViewEmbed)
          Positioned(
            right: 3.w,
            bottom: 20.h,
            child: GestureDetector(
              onTap: _toggleMute,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.35),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isMuted ? Icons.volume_off_rounded : Icons.volume_up_rounded,
                      color: Colors.white,
                      size: 26,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _isMuted ? 'Unmute' : 'Mute',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  // ---- Native video player (CDN stream URLs) ----

  Widget _buildNativePlayer() {
    return GestureDetector(
      onTap: () {
        if (_videoController!.value.isPlaying) {
          _videoController!.pause();
        } else {
          _videoController!.play();
        }
      },
      child: SizedBox.expand(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: _videoController!.value.size.width,
            height: _videoController!.value.size.height,
            child: VideoPlayer(_videoController!),
          ),
        ),
      ),
    );
  }

  // ---- WebView embed player (YouTube + fallbacks) ----

  Widget _buildWebViewPlayer() {
    final platform = VideoEmbedHelper.detectPlatform(widget.videoUrl);

    if (platform == VideoPlatform.youtube) {
      return _buildYoutubeWebView();
    }
    return _buildGenericWebView();
  }

  /// YouTube: Use iframe embed for best quality and reliability.
  Widget _buildYoutubeWebView() {
    final videoId = VideoEmbedHelper.extractYoutubeVideoId(widget.videoUrl);
    if (videoId == null) return _buildGenericWebView();

    // Use youtube-nocookie.com iframe embed for better quality + privacy
    final embedHtml = '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no">
  <meta name="referrer" content="strict-origin-when-cross-origin">
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    html, body { width: 100%; height: 100%; background: #000; overflow: hidden; }
    iframe { position: absolute; top: 0; left: 0; width: 100%; height: 100%; border: none; }
  </style>
  <script>
    console.log = function(){};
    console.warn = function(){};
    console.info = function(){};
    console.debug = function(){};
  </script>
</head>
<body>
  <iframe 
    src="https://www.youtube-nocookie.com/embed/$videoId?autoplay=1&mute=0&playsinline=1&controls=1&rel=0&modestbranding=1&showinfo=0&iv_load_policy=3&loop=1&playlist=$videoId&enablejsapi=1"
    referrerpolicy="strict-origin-when-cross-origin"
    allow="autoplay; encrypted-media; accelerometer; gyroscope; picture-in-picture"
    allowfullscreen>
  </iframe>
</body>
</html>
''';

    return Stack(
      children: [
        InAppWebView(
          initialData: InAppWebViewInitialData(
            data: embedHtml,
            baseUrl: WebUri('https://saveitai.app'),
          ),
          initialSettings: _webViewSettings(),
          onWebViewCreated: (controller) => _webViewController = controller,
          onConsoleMessage: (controller, consoleMessage) {
            // Suppress all WebView console messages to prevent log spam
          },
          onLoadStop: (controller, url) {
            // Nothing needed — iframe handles autoplay
          },
        ),
        _WebViewLoadingOverlay(thumbnailUrl: widget.thumbnailUrl),
      ],
    );
  }

  /// Generic WebView for non-YouTube platforms (Instagram, Twitter, Facebook).
  Widget _buildGenericWebView() {
    final embedHtml = VideoEmbedHelper.generateEmbedHtml(widget.videoUrl);

    return Stack(
      children: [
        InAppWebView(
          initialData: InAppWebViewInitialData(data: embedHtml),
          initialSettings: _webViewSettings(),
          onWebViewCreated: (controller) => _webViewController = controller,
          onConsoleMessage: (controller, consoleMessage) {
            // Suppress all WebView console messages to prevent log spam
          },
          onLoadStop: (controller, url) {
            // Try auto-play for generic embeds
            controller.evaluateJavascript(source: '''
              var videos = document.querySelectorAll('video');
              videos.forEach(function(v) {
                v.play().catch(function() {});
              });
            ''');
          },
        ),
        _WebViewLoadingOverlay(thumbnailUrl: widget.thumbnailUrl),
      ],
    );
  }

  InAppWebViewSettings _webViewSettings() {
    return InAppWebViewSettings(
      mediaPlaybackRequiresUserGesture: false,
      allowsInlineMediaPlayback: true,
      iframeAllowFullscreen: true,
      javaScriptEnabled: true,
      transparentBackground: true,
      supportZoom: false,
      disableHorizontalScroll: true,
      disableVerticalScroll: true,
      useHybridComposition: true,
      userAgent:
          'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 '
          '(KHTML, like Gecko) Chrome/121.0.0.0 Mobile Safari/537.36',
    );
  }

  // ---- Loading & Error states ----

  Widget _buildLoadingState() {
    return Container(
      color: Colors.black,
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.thumbnailUrl != null && widget.thumbnailUrl!.isNotEmpty)
            Image.network(
              widget.thumbnailUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          Container(color: Colors.black.withValues(alpha: 0.4)),
          const Center(
            child: SLoadingAnimation(size: 48, color: Colors.white, strokeWidth: 3.5),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Container(
      color: Colors.black,
      width: double.infinity,
      height: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (widget.thumbnailUrl != null && widget.thumbnailUrl!.isNotEmpty)
            Image.network(
              widget.thumbnailUrl!,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          Container(color: Colors.black.withValues(alpha: 0.5)),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.videocam_off_rounded, color: Colors.white38, size: 40),
                const SizedBox(height: 12),
                Text(
                  _errorMessage ?? 'Video unavailable',
                  style: const TextStyle(color: Colors.white60, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    setState(() => _mode = _PlayerMode.loading);
                    _initPlayer();
                  },
                  icon: const Icon(Icons.refresh, size: 18),
                  label: const Text('Retry'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.white24,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Temporary loading overlay shown while WebView is rendering.
/// Auto-fades out after a short delay once the WebView has had time to load.
class _WebViewLoadingOverlay extends StatefulWidget {
  final String? thumbnailUrl;
  const _WebViewLoadingOverlay({this.thumbnailUrl});

  @override
  State<_WebViewLoadingOverlay> createState() => _WebViewLoadingOverlayState();
}

class _WebViewLoadingOverlayState extends State<_WebViewLoadingOverlay> {
  bool _visible = true;

  @override
  void initState() {
    super.initState();
    // Give the WebView 2 seconds to start rendering, then fade out
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _visible = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: _visible ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 500),
      child: IgnorePointer(
        ignoring: !_visible,
        child: Container(
          color: Colors.black,
          width: double.infinity,
          height: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (widget.thumbnailUrl != null && widget.thumbnailUrl!.isNotEmpty)
                Image.network(
                  widget.thumbnailUrl!,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                ),
              Container(color: Colors.black.withValues(alpha: 0.4)),
              const Center(
                child: SLoadingAnimation(size: 48, color: Colors.white, strokeWidth: 3.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

