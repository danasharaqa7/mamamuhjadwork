import 'package:flutter/material.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class YoutubeShortPlayer extends StatefulWidget {
  final VideoContent video;

  const YoutubeShortPlayer({super.key, required this.video});

  @override
  State<YoutubeShortPlayer> createState() => _YoutubeShortPlayerState();
}

class _YoutubeShortPlayerState extends State<YoutubeShortPlayer> {
  YoutubePlayerController? _controller;
  String? _videoId;

  @override
  void initState() {
    super.initState();
    // --- FIX: Check for a valid video ID before initializing the controller ---
    if (widget.video.videoUrl.isNotEmpty) {
      _videoId = YoutubePlayer.convertUrlToId(widget.video.videoUrl);
    }
    if (_videoId != null && _videoId!.isNotEmpty) {
      _controller = YoutubePlayerController(
        initialVideoId: _videoId!,
        flags: const YoutubePlayerFlags(
          autoPlay: true,
          mute: false,
          loop: true,
          forceHD: true,
          isLive: false,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // If the controller was never created due to a missing ID, show an error message.
    if (_controller == null) {
      return Container(
        color: Colors.black,
        alignment: Alignment.center,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.error_outline,
              color: AppColors.primaryRed,
              size: 48,
            ),
            const SizedBox(height: 16),
            const Text(
              'حدث خطأ في تحميل الفيديو',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
            Text(
              widget.video.title,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          ],
        ),
      );
    }

    // If the controller exists, show the player.
    return Container(
      color: Colors.black,
      child: YoutubePlayer(
        controller: _controller!,
        showVideoProgressIndicator: true,
        progressIndicatorColor: Colors.redAccent,
        progressColors: const ProgressBarColors(
          playedColor: Colors.red,
          handleColor: Colors.redAccent,
        ),
      ),
    );
  }
}
