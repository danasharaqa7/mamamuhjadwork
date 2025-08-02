import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:muhjaaa/utils/app_colors.dart';

abstract class ContentItem extends Equatable {
  final String id;
  final bool isFavorited;

  const ContentItem({required this.id, required this.isFavorited});

  ContentItem copyWith({bool? isFavorited});

  @override
  List<Object?> get props => [id, isFavorited];
}

class VideoContent extends ContentItem {
  final String title;
  final String source;
  final String videoUrl;

  const VideoContent({
    required super.id,
    required super.isFavorited,
    required this.title,
    required this.source,
    required this.videoUrl,
  });

  @override
  List<Object?> get props => [id, isFavorited, title, source, videoUrl];

  @override
  VideoContent copyWith({bool? isFavorited}) {
    return VideoContent(
      id: id,
      isFavorited: isFavorited ?? this.isFavorited,
      title: title,
      source: source,
      videoUrl: videoUrl,
    );
  }

  factory VideoContent.fromJson(Map<String, dynamic> json) {
    return VideoContent(
      id: (json['id'] as int).toString(),
      isFavorited: json['is_favorited'] as bool? ?? false,
      title: json['title'] as String? ?? 'Video Title',
      source: json['source'] as String? ?? 'YouTube',
      videoUrl: json['youtube_url'] as String? ?? '',
    );
  }
}

class CardContent extends ContentItem {
  final String title;
  final String? coverImage;
  final String? detailImage;
  final String? description;

  const CardContent({
    required super.id,
    required super.isFavorited,
    required this.title,
    this.coverImage,
    this.detailImage,
    this.description,
  });

  String get listImageUrl =>
      coverImage ??
      'https://via.placeholder.com/600x400.png/E7605A/FFFFFF?text=Cover';
  String get detailImageUrl =>
      detailImage ?? listImageUrl; // Fallback to list image if detail is null

  factory CardContent.fromJson(Map<String, dynamic> json) {
    return CardContent(
      id: (json['id'] as int).toString(),
      isFavorited: json['is_favorited'] as bool? ?? false,
      title: json['title'] as String? ?? 'معلومات',
      coverImage: json['cover_image'] as String?,
      detailImage: json['image'] as String?,
      description: json['description'] as String?,
    );
  }

  @override
  List<Object?> get props =>
      [id, isFavorited, title, coverImage, detailImage, description];

  @override
  CardContent copyWith({bool? isFavorited, String? description}) {
    return CardContent(
      id: id,
      isFavorited: isFavorited ?? this.isFavorited,
      title: title,
      coverImage: coverImage,
      detailImage: detailImage,
      description: description ?? this.description,
    );
  }
}

class ArticleContent extends ContentItem {
  final String title;
  final String snippet;
  final String? content;
  final String author;
  final String date;
  final String imageUrl; // This model is correct as it only has one image
  final Color cardColor;

  const ArticleContent({
    required super.id,
    required super.isFavorited,
    required this.title,
    required this.snippet,
    this.content,
    required this.author,
    required this.date,
    required this.imageUrl, // It has imageUrl
    required this.cardColor,
  });

  factory ArticleContent.fromJson(Map<String, dynamic> json) {
    String fullContent = json['content'] as String? ?? '';
    String snippet = fullContent.length > 100
        ? '${fullContent.substring(0, 100)}...'
        : fullContent;

    String formattedDate = 'تاريخ غير معروف';
    if (json['created_at'] != null) {
      try {
        final parsedDate = DateTime.parse(json['created_at'] as String);
        formattedDate = DateFormat('yyyy/MM/dd').format(parsedDate);
      } catch (e) {
        // Keep default
      }
    }

    final id = json['id'] as int? ?? 0;
    final cardColors = [
      AppColors.primaryOrange,
      AppColors.primaryRed,
      const Color(0xFF69C0C4),
    ];

    return ArticleContent(
      id: id.toString(),
      isFavorited: false,
      title: json['title'] as String,
      snippet: snippet,
      content: fullContent,
      author: json['author'] as String? ?? 'فريق ماما مهجة',
      date: formattedDate,
      imageUrl:
          json['image'] as String? ?? 'https://picsum.photos/seed/$id/400/300',
      cardColor: cardColors[id % cardColors.length],
    );
  }

  @override
  List<Object?> get props => [
        id,
        isFavorited,
        title,
        snippet,
        content,
        author,
        date,
        imageUrl,
        cardColor,
      ];

  @override
  ArticleContent copyWith({
    bool? isFavorited,
    Color? cardColor,
    String? content,
  }) {
    return ArticleContent(
      id: id,
      isFavorited: isFavorited ?? this.isFavorited,
      title: title,
      snippet: snippet,
      content: content ?? this.content,
      author: author,
      date: date,
      imageUrl: imageUrl,
      cardColor: cardColor ?? this.cardColor,
    );
  }
}
