import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:movies_test/model/movie_video.dart';
import 'package:movies_test/utilities/color.dart';
import 'package:movies_test/utilities/dimensions.dart';
import 'package:movies_test/widget/widget.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:webview_flutter_android/webview_flutter_android.dart';
import 'package:webview_flutter_wkwebview/webview_flutter_wkwebview.dart';

class TrailerScreenArgs {
  final String initialVideoKey;
  final String movieTitle;
  final List<MovieVideo> videos;

  const TrailerScreenArgs({
    required this.initialVideoKey,
    this.movieTitle = '',
    this.videos = const [],
  });
}

class TrailerScreen extends StatefulWidget {
  final String videoKey;
  final String movieTitle;
  final List<MovieVideo> videos;

  const TrailerScreen({
    super.key,
    required this.videoKey,
    this.movieTitle = '',
    this.videos = const [],
  });

  @override
  State<TrailerScreen> createState() => _TrailerScreenState();
}

class _TrailerScreenState extends State<TrailerScreen> {
  static final RegExp _validYoutubeKeyRegex = RegExp(r'^[a-zA-Z0-9_-]{6,20}$');
  static const String _embedBaseUrl = 'https://com.example.moviestest';

  WebViewController? _webViewController;
  late String _activeVideoKey;
  bool _isLoading = true;
  bool _hasLoadError = false;
  String _errorMessage = '';

  bool get _hasValidKey => _validYoutubeKeyRegex.hasMatch(_activeVideoKey);

  @override
  void initState() {
    super.initState();
    _activeVideoKey = widget.videoKey.trim();
    if (_hasValidKey) {
      _initWebViewController();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _loadVideo(_activeVideoKey);
        }
      });
    }
  }

  void _initWebViewController() {
    late final PlatformWebViewControllerCreationParams params;
    if (WebViewPlatform.instance is WebKitWebViewPlatform) {
      params = WebKitWebViewControllerCreationParams(
        allowsInlineMediaPlayback: true,
        mediaTypesRequiringUserAction: const <PlaybackMediaTypes>{},
      );
    } else {
      params = const PlatformWebViewControllerCreationParams();
    }

    final controller = WebViewController.fromPlatformCreationParams(params)
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(AppColors.black)
      ..enableZoom(false)
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageStarted: (_) {
            if (!mounted) return;
            setState(() {
              _isLoading = true;
              _hasLoadError = false;
              _errorMessage = '';
            });
          },
          onProgress: (progress) {
            if (!mounted) return;
            if (progress >= 85 && _isLoading) {
              setState(() {
                _isLoading = false;
              });
            }
          },
          onPageFinished: (_) {
            if (!mounted) return;
            setState(() {
              _isLoading = false;
            });
          },
          onWebResourceError: (error) {
            if (error.isForMainFrame != true || !mounted) return;
            setState(() {
              _isLoading = false;
              _hasLoadError = true;
              _errorMessage = error.description.isNotEmpty
                  ? error.description
                  : 'Unable to load trailer player.';
            });
          },
          onNavigationRequest: _handleNavigationRequest,
        ),
      );

    final platform = controller.platform;
    if (platform is AndroidWebViewController) {
      platform.setMediaPlaybackRequiresUserGesture(false);
    } else if (platform is WebKitWebViewController) {
      platform.setAllowsBackForwardNavigationGestures(false);
    }

    _webViewController = controller;
  }

  NavigationDecision _handleNavigationRequest(NavigationRequest request) {
    if (!request.isMainFrame) {
      return NavigationDecision.navigate;
    }

    if (request.url == 'about:blank') {
      return NavigationDecision.navigate;
    }

    final uri = Uri.tryParse(request.url);
    if (uri == null) {
      return NavigationDecision.prevent;
    }

    final host = uri.host.toLowerCase();
    if (host == 'com.example.moviestest') {
      return NavigationDecision.navigate;
    }

    final isEmbedHost =
        host == 'www.youtube.com' ||
        host == 'youtube.com' ||
        host == 'www.youtube-nocookie.com' ||
        host == 'youtube-nocookie.com';
    if (isEmbedHost && uri.path.startsWith('/embed/')) {
      return NavigationDecision.navigate;
    }

    if ((host.contains('youtube.com') && uri.path == '/watch') ||
        host == 'youtu.be') {
      launchUrl(uri, mode: LaunchMode.externalApplication);
      return NavigationDecision.prevent;
    }

    return NavigationDecision.prevent;
  }

  Future<void> _loadVideo(String videoId) async {
    final controller = _webViewController;
    if (controller == null) return;
    try {
      await controller.loadHtmlString(
        _buildEmbedHtml(videoId),
        baseUrl: _embedBaseUrl,
      );
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _hasLoadError = true;
        _errorMessage = 'Unable to initialize trailer player.';
      });
    }
  }

  String _buildEmbedHtml(String videoId) {
    return '''
<!DOCTYPE html>
<html lang="en">
  <head>
    <meta charset="UTF-8" />
    <meta
      name="viewport"
      content="width=device-width, initial-scale=1.0, maximum-scale=1.0, user-scalable=no"
    />
    <meta name="referrer" content="strict-origin-when-cross-origin" />
    <style>
      * {
        box-sizing: border-box;
      }
      html,
      body {
        margin: 0;
        padding: 0;
        width: 100%;
        height: 100%;
        background-color: #000000;
        overflow: hidden;
      }
      iframe {
        position: absolute;
        inset: 0;
        width: 100%;
        height: 100%;
        border: 0;
      }
    </style>
  </head>
  <body>
    <iframe
      src="https://www.youtube.com/embed/$videoId?autoplay=1&playsinline=1&rel=0&modestbranding=1&fs=1"
      referrerpolicy="strict-origin-when-cross-origin"
      allow="accelerometer; autoplay; clipboard-write; encrypted-media; gyroscope; picture-in-picture; web-share"
      allowfullscreen
      webkitallowfullscreen
    ></iframe>
  </body>
</html>
''';
  }

  @override
  void dispose() {
    try {
      _webViewController?.loadRequest(Uri.parse('about:blank'));
    } catch (_) {}
    super.dispose();
  }

  void _retryLoad() {
    if (!_hasValidKey || _webViewController == null) return;
    setState(() {
      _isLoading = true;
      _hasLoadError = false;
      _errorMessage = '';
    });
    _loadVideo(_activeVideoKey);
  }

  void _selectVideo(MovieVideo video) {
    final nextKey = video.key.trim();
    if (!_validYoutubeKeyRegex.hasMatch(nextKey) || nextKey == _activeVideoKey) {
      return;
    }
    setState(() {
      _activeVideoKey = nextKey;
      _isLoading = true;
      _hasLoadError = false;
      _errorMessage = '';
    });
    _loadVideo(nextKey);
  }

  Future<void> _openInYoutube() async {
    if (!_hasValidKey) return;
    final uri = Uri.parse('https://www.youtube.com/watch?v=$_activeVideoKey');
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open YouTube externally.'),
        ),
      );
    }
  }

  MovieVideo? get _activeVideo {
    for (final v in widget.videos) {
      if (v.key == _activeVideoKey) return v;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final activeVideo = _activeVideo;
    final youtubePlaylist = widget.videos
        .where((v) => v.isYoutube)
        .toList(growable: false);
    final isWideLandscape = Dimensions.isLandscapeWide(context);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        title: Text(
          widget.movieTitle.isNotEmpty ? widget.movieTitle : 'Trailer',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        actions: [
          if (_hasValidKey)
            IconButton(
              tooltip: 'Open in YouTube',
              onPressed: _openInYoutube,
              icon: Icon(
                Icons.open_in_new_rounded,
                size: Dimensions.iconSizeDefault + 2,
              ),
            ),
        ],
      ),
      body: !_hasValidKey
          ? const StateFeedbackView(
              icon: Icons.videocam_off_outlined,
              accentColor: AppColors.error,
              title: 'Trailer unavailable',
              message:
                  'A valid YouTube video key was not provided for this title.',
            )
          : isWideLandscape
              ? _buildWideLandscapeLayout(
                  context,
                  activeVideo,
                  youtubePlaylist,
                )
              : _buildPortraitLayout(
                  context,
                  activeVideo,
                  youtubePlaylist,
                ),
    );
  }

  Widget _buildPlayerSurface() {
    return AspectRatio(
      aspectRatio: 16 / 9,
      child: Container(
        color: AppColors.black,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (_webViewController != null)
              WebViewWidget(controller: _webViewController!),
            IgnorePointer(
              ignoring: !_isLoading,
              child: AnimatedOpacity(
                opacity: _isLoading ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 240),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CachedNetworkImage(
                      imageUrl:
                          'https://img.youtube.com/vi/$_activeVideoKey/hqdefault.jpg',
                      fit: BoxFit.cover,
                      errorWidget: (_, _, _) => const SizedBox.shrink(),
                    ),
                    Container(
                      color: AppColors.black.withValues(alpha: 0.45),
                    ),
                    const Center(
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                          strokeWidth: 2.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_hasLoadError)
              Container(
                color: AppColors.background,
                padding: EdgeInsets.symmetric(
                  horizontal: Dimensions.paddingHorizontalSize,
                  vertical: Dimensions.paddingVerticalSize * 0.75,
                ),
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: AppColors.error,
                        size: Dimensions.iconSizeLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _errorMessage.isNotEmpty
                            ? _errorMessage
                            : 'Unable to load trailer player.',
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: CinemaBodyFont.smRegular.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 10,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          FilledButton.icon(
                            onPressed: _retryLoad,
                            style: FilledButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: AppColors.black,
                            ),
                            icon: Icon(
                              Icons.refresh_rounded,
                              size: Dimensions.iconSizeDefault,
                            ),
                            label: Text(
                              'Retry',
                              style: CinemaBodyFont.xsSemiBold.copyWith(
                                color: AppColors.black,
                              ),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: _openInYoutube,
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.textPrimary,
                              side: const BorderSide(color: AppColors.border),
                            ),
                            icon: Icon(
                              Icons.open_in_new_rounded,
                              size: Dimensions.iconSizeDefault,
                            ),
                            label: Text(
                              'Open in YouTube',
                              style: CinemaBodyFont.xsSemiBold.copyWith(
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildPortraitLayout(
    BuildContext context,
    MovieVideo? activeVideo,
    List<MovieVideo> youtubePlaylist,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildPlayerSurface(),
        _buildActiveVideoInfo(context, activeVideo),
        if (youtubePlaylist.length > 1) ...[
          const Divider(height: 1),
          _buildPlaylistHeader(),
          Expanded(
            child: _buildPlaylistList(youtubePlaylist),
          ),
        ],
      ],
    );
  }

  Widget _buildWideLandscapeLayout(
    BuildContext context,
    MovieVideo? activeVideo,
    List<MovieVideo> youtubePlaylist,
  ) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          flex: 6,
          child: Center(
            child: _buildPlayerSurface(),
          ),
        ),
        const VerticalDivider(width: 1, color: AppColors.border),
        Expanded(
          flex: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildActiveVideoInfo(context, activeVideo),
              if (youtubePlaylist.length > 1) ...[
                const Divider(height: 1),
                _buildPlaylistHeader(),
                Expanded(
                  child: _buildPlaylistList(youtubePlaylist),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActiveVideoInfo(BuildContext context, MovieVideo? activeVideo) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Dimensions.paddingHorizontalSize,
        Dimensions.paddingVerticalSize * 0.9,
        Dimensions.paddingHorizontalSize,
        Dimensions.paddingVerticalSize * 0.6,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (activeVideo != null && activeVideo.type.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.38),
                      ),
                    ),
                    child: Text(
                      activeVideo.official
                          ? 'Official ${activeVideo.type}'
                          : activeVideo.type,
                      style: CinemaMetaFont.badge.copyWith(
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                Text(
                  activeVideo?.name.isNotEmpty == true
                      ? activeVideo!.name
                      : 'Official Video',
                  style: CinemaDisplayFont.titleLarge,
                ),
              ],
            ),
          ),
          SizedBox(width: Dimensions.widthSize),
          OutlinedButton.icon(
            onPressed: _openInYoutube,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.textPrimary,
              side: const BorderSide(color: AppColors.border),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Dimensions.radius - 2),
              ),
            ),
            icon: Icon(
              Icons.open_in_new_rounded,
              size: Dimensions.iconSizeDefault,
            ),
            label: Text(
              'YouTube',
              style: CinemaBodyFont.xsSemiBold.copyWith(
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPlaylistHeader() {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        Dimensions.paddingHorizontalSize,
        14,
        Dimensions.paddingHorizontalSize,
        8,
      ),
      child: Text(
        'MORE VIDEOS',
        style: CinemaMetaFont.eyebrow,
      ),
    );
  }

  Widget _buildPlaylistList(List<MovieVideo> youtubePlaylist) {
    return ListView.separated(
      padding: EdgeInsets.fromLTRB(
        Dimensions.paddingHorizontalSize,
        4,
        Dimensions.paddingHorizontalSize,
        Dimensions.paddingVerticalSize,
      ),
      itemCount: youtubePlaylist.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final video = youtubePlaylist[index];
        final isSelected = video.key == _activeVideoKey;
        return InkWell(
          onTap: () => _selectVideo(video),
          borderRadius: BorderRadius.circular(Dimensions.radius),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppColors.primary.withValues(alpha: 0.12)
                  : AppColors.surface,
              borderRadius: BorderRadius.circular(Dimensions.radius),
              border: Border.all(
                color: isSelected ? AppColors.primary : AppColors.border,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.equalizer_rounded
                      : Icons.play_circle_outline_rounded,
                  color:
                      isSelected ? AppColors.primary : AppColors.textSecondary,
                  size: Dimensions.iconSizeLarge - 2,
                ),
                SizedBox(width: Dimensions.widthSize),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        video.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: CinemaBodyFont.smSemiBold.copyWith(
                          color: isSelected
                              ? AppColors.primary
                              : AppColors.textPrimary,
                        ),
                      ),
                      if (video.type.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          video.official
                              ? 'Official ${video.type}'
                              : video.type,
                          style: CinemaMetaFont.badge.copyWith(
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
