// lib/presentation/reels_feed/widgets/reel_video_player.dart

import 'package:flutter/material.dart';
import 'package:flutter_inappwebview/flutter_inappwebview.dart';
import './video_embed_helper.dart';

class ReelVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final bool isActive;

  const ReelVideoPlayer({
    super.key,
    required this.videoUrl,
    required this.isActive,
  });

  @override
  State<ReelVideoPlayer> createState() => _ReelVideoPlayerState();
}

class _ReelVideoPlayerState extends State<ReelVideoPlayer> {
  InAppWebViewController? _webViewController;
  bool _isLoading = true;

  late final VideoPlatform _platform;

  @override
  void initState() {
    super.initState();
    _platform = VideoEmbedHelper.detectPlatform(widget.videoUrl);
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

  void _pauseVideo() {
    _webViewController?.evaluateJavascript(source: '''
      var videos = document.querySelectorAll('video');
      videos.forEach(function(v) { v.pause(); });
    ''');
  }

  void _resumeVideo() {
    _webViewController?.evaluateJavascript(source: '''
      var videos = document.querySelectorAll('video');
      videos.forEach(function(v) {
        v.muted = true;
        v.play().then(function() {
          setTimeout(function() { v.muted = false; }, 300);
        }).catch(function() {});
      });
    ''');
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Container(
          color: Colors.black,
          width: double.infinity,
          height: double.infinity,
          child: _buildWebView(),
        ),
        if (_isLoading)
          const Center(
            child: CircularProgressIndicator(
              color: Colors.white,
              strokeWidth: 2,
            ),
          ),
      ],
    );
  }

  Widget _buildWebView() {
    if (_platform == VideoPlatform.youtube) {
      return _buildYoutubeWebView();
    }
    return _buildGenericWebView();
  }

  /// For YouTube: Load the mobile YouTube shorts/watch page directly.
  /// This renders the video natively at the correct aspect ratio (vertical for shorts)
  /// and avoids all embed API errors.
  Widget _buildYoutubeWebView() {
    final videoId = VideoEmbedHelper.extractYoutubeVideoId(widget.videoUrl);
    if (videoId == null) return _buildGenericWebView();

    // Use the YouTube shorts URL for vertical playback experience
    final url = 'https://www.youtube.com/shorts/$videoId';

    return InAppWebView(
      initialUrlRequest: URLRequest(url: WebUri(url)),
      initialSettings: _webViewSettings(),
      onWebViewCreated: (controller) => _webViewController = controller,
      onLoadStop: (controller, url) {
        if (mounted) setState(() => _isLoading = false);
        // Inject CSS to hide YouTube UI chrome and auto-play
        controller.evaluateJavascript(source: '''
          // Hide YouTube chrome elements
          var style = document.createElement('style');
          style.textContent = `
            ytm-header, ytm-pivot-bar-renderer, .player-controls-top,
            .watch-below-the-player, ytm-comments-entry-point-header-renderer,
            ytm-engagement-panel-section-list-renderer,
            .related-chips-slot-wrapper, ytm-item-section-renderer,
            .slim-video-action-bar-actions, #menu-button,
            ytm-shorts-info-panel-renderer,
            .reel-player-overlay-actions { display: none !important; }
            .player-container, .html5-video-container, video {
              width: 100vw !important; height: 100vh !important;
              object-fit: cover !important;
            }
          `;
          document.head.appendChild(style);

          // Auto-play: try to play the video repeatedly until it starts
          function tryAutoPlay() {
            var video = document.querySelector('video');
            if (video) {
              video.muted = true;
              video.play().then(function() {
                // Unmute after a short delay once playing
                setTimeout(function() { video.muted = false; }, 500);
              }).catch(function() {
                // If play fails, try clicking the player area
                var playBtn = document.querySelector('.player-container, .html5-video-player, .ytp-large-play-button');
                if (playBtn) playBtn.click();
              });
            } else {
              setTimeout(tryAutoPlay, 300);
            }
          }
          setTimeout(tryAutoPlay, 500);
        ''');
      },
    );
  }

  /// For non-YouTube platforms: Use HTML embed approach
  Widget _buildGenericWebView() {
    final embedHtml = VideoEmbedHelper.generateEmbedHtml(widget.videoUrl);

    return InAppWebView(
      initialData: InAppWebViewInitialData(
        data: embedHtml,
        mimeType: 'text/html',
        encoding: 'utf-8',
      ),
      initialSettings: _webViewSettings(),
      onWebViewCreated: (controller) => _webViewController = controller,
      onLoadStop: (controller, url) {
        if (mounted) setState(() => _isLoading = false);
      },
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
      // Use a standard mobile Chrome user agent so YouTube serves mobile site
      userAgent:
          'Mozilla/5.0 (Linux; Android 14; Pixel 8) AppleWebKit/537.36 '
          '(KHTML, like Gecko) Chrome/121.0.0.0 Mobile Safari/537.36',
    );
  }
}


