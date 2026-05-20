import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/ad_provider.dart';
import '../models/advertisement.dart';
import '../utils/theme.dart';
import '../utils/constants.dart';

class AdBanner extends StatelessWidget {
  final String placement;
  
  const AdBanner({
    super.key,
    required this.placement,
  });

  @override
  Widget build(BuildContext context) {
    return Consumer<AdProvider>(
      builder: (context, adProvider, child) {
        final ads = adProvider.getAdsByPlacement(placement);
        
        if (ads.isEmpty) return const SizedBox.shrink();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Row(
                children: [
                  const Icon(Icons.campaign_rounded, size: 16, color: AppTheme.onSurfaceSubtle),
                  const SizedBox(width: 4),
                  Text(
                    'Sponsored',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.onSurfaceSubtle.withOpacity(0.6),
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 200, // Increased height to accommodate video controls better
              child: PageView.builder(
                itemCount: ads.length,
                controller: PageController(viewportFraction: 0.92),
                itemBuilder: (context, index) {
                  final ad = ads[index];
                  return _AdCard(ad: ad);
                },
              ),
            ),
            const SizedBox(height: 16),
          ],
        );
      },
    );
  }
}

class _AdCard extends StatelessWidget {
  final Advertisement ad;

  const _AdCard({required this.ad});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: AppTheme.cardDecoration.copyWith(
        borderRadius: BorderRadius.circular(24),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => _handleAdTap(ad),
            child: Stack(
              children: [
                // Media (Image or Video)
                Positioned.fill(
                  child: ad.mediaType == 'video'
                      ? _VideoAdPlayer(url: AppConstants.getFullImageUrl(ad.imageUrl))
                      : (ad.imageUrl != null && ad.imageUrl!.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: AppConstants.getFullImageUrl(ad.imageUrl),
                              fit: BoxFit.cover,
                              placeholder: (context, url) => Container(
                                color: AppTheme.primaryColor.withOpacity(0.05),
                                child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
                              ),
                              errorWidget: (context, url, error) => Container(
                                color: AppTheme.primaryColor.withOpacity(0.05),
                                child: const Icon(Icons.image_not_supported_outlined, color: AppTheme.onSurfaceSubtle),
                              ),
                            )
                          : Container(color: AppTheme.primaryColor.withOpacity(0.05))),
                ),
                // Gradient Overlay (only for images or if you want it over video)
                if (ad.mediaType != 'video')
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.1),
                            Colors.black.withOpacity(0.7),
                          ],
                        ),
                      ),
                    ),
                  ),
                // Content
                Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppTheme.secondaryColor,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'OFFER',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ).animate().shimmer(delay: 2.seconds, duration: 1.5.seconds),
                      const SizedBox(height: 8),
                      Text(
                        ad.title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          shadows: [
                            Shadow(blurRadius: 4, color: Colors.black45, offset: Offset(0, 2)),
                          ],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        ad.content,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.9),
                          fontSize: 13,
                          shadows: const [
                            Shadow(blurRadius: 4, color: Colors.black45, offset: Offset(0, 1)),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ).animate().fadeIn().scale(delay: 200.ms);
  }

  void _handleAdTap(Advertisement ad) async {
    if (ad.linkUrl != null && ad.linkUrl!.isNotEmpty) {
      final url = Uri.parse(ad.linkUrl!);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      }
    }
  }
}

class _VideoAdPlayer extends StatefulWidget {
  final String url;
  const _VideoAdPlayer({required this.url});

  @override
  State<_VideoAdPlayer> createState() => _VideoAdPlayerState();
}

class _VideoAdPlayerState extends State<_VideoAdPlayer> {
  late VideoPlayerController _videoPlayerController;
  ChewieController? _chewieController;

  @override
  void initState() {
    super.initState();
    _initializePlayer();
  }

  Future<void> _initializePlayer() async {
    _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(widget.url));
    await _videoPlayerController.initialize();
    
    _chewieController = ChewieController(
      videoPlayerController: _videoPlayerController,
      autoPlay: true,
      looping: true,
      showControls: false, // Keep it clean for ads
      aspectRatio: _videoPlayerController.value.aspectRatio,
      allowFullScreen: false,
      allowMuting: true,
    );
    
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _videoPlayerController.dispose();
    _chewieController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_chewieController != null && _chewieController!.videoPlayerController.value.isInitialized) {
      return Chewie(controller: _chewieController!);
    } else {
      return const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      );
    }
  }
}
