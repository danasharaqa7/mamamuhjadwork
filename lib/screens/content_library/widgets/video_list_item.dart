// lib/screens/content_library/widgets/video_list_item.dart

import 'package:flutter/material.dart';
import 'package:muhjaaa/models/content_models.dart';
import 'package:muhjaaa/routes/app_routes.dart';
import 'package:muhjaaa/utils/app_colors.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoListItem extends StatelessWidget {
  final VideoContent video;

  const VideoListItem({super.key, required this.video});

  @override
  Widget build(BuildContext context) {
    final videoId = YoutubePlayer.convertUrlToId(video.videoUrl);

    return GestureDetector(
      onTap: () {
        if (videoId != null && videoId.isNotEmpty) {
          Navigator.pushNamed(context, AppRoutes.videoPlayer, arguments: video);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'رابط الفيديو غير صالح',
                textAlign: TextAlign.right,
              ),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      child: Card(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
        ),
        elevation: 3,
        shadowColor: Colors.black.withOpacity(0.1),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          alignment: Alignment.bottomCenter,
          children: [
            // Video Thumbnail
            if (videoId != null && videoId.isNotEmpty)
              Positioned.fill(
                child: Image.network(
                  YoutubePlayer.getThumbnail(videoId: videoId),
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) =>
                      _buildErrorPlaceholder(),
                ),
              )
            else
              _buildErrorPlaceholder(),

            // Gradient Overlay for Text Readability
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    Colors.black.withOpacity(0.8),
                    Colors.black.withOpacity(0.0),
                  ],
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  stops: const [0.0, 0.7],
                ),
              ),
            ),

            // Play Icon
            const Center(
              child: Icon(
                Icons.play_circle_fill_rounded,
                color: Colors.white70,
                size: 50,
              ),
            ),

            // Title and Source at the bottom
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Padding(
                padding: const EdgeInsets.all(10.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      video.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        shadows: [Shadow(blurRadius: 2, color: Colors.black87)],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      video.source,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        shadows: [Shadow(blurRadius: 1, color: Colors.black87)],
                      ),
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

  Widget _buildErrorPlaceholder() {
    return Container(
      color: AppColors.lightGrey20,
      child: const Center(
        child: Icon(
          Icons.videocam_off_outlined,
          color: AppColors.lightGrey,
          size: 50,
        ),
      ),
    );
  }
}
