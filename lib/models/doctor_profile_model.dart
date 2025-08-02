// lib/models/doctor_profile_model.dart

import 'package:equatable/equatable.dart';

class TimeSlot extends Equatable {
  final String date;
  final String time;

  const TimeSlot({required this.date, required this.time});

  factory TimeSlot.fromJson(Map<String, dynamic> json) {
    return TimeSlot(
      date: json['date'] as String? ?? '',
      time: (json['time'] as String? ?? '').substring(0, 5),
    );
  }

  @override
  List<Object?> get props => [date, time];
}

class DoctorProfile extends Equatable {
  final String id;
  final String name;
  final String specialty;
  final String imageUrl;
  final bool isVerified;
  final int experienceYears;
  final double rating;
  final bool isFollowed;
  final List<TimeSlot> bookingSlots;
  final List<TimeSlot> consultationSlots;
  final String? type;

  const DoctorProfile({
    required this.id,
    required this.name,
    required this.specialty,
    required this.imageUrl,
    required this.isVerified,
    required this.experienceYears,
    required this.rating,
    required this.isFollowed,
    required this.bookingSlots,
    required this.consultationSlots,
    this.type,
  });

  factory DoctorProfile.fromJson(Map<String, dynamic> json) {
    final availableSlots =
        json['available_slots'] as Map<String, dynamic>? ?? {};

    List<TimeSlot> parseSlots(List<dynamic>? slotList) {
      if (slotList == null) return [];
      return slotList
          .map((data) => TimeSlot.fromJson(data as Map<String, dynamic>))
          .toList();
    }

    // ✅ --- THE FINAL FIX IS HERE --- ✅
    // We get the raw URL and immediately call .trim() to remove whitespace.
    String imageUrl = (json['image_url'] as String? ?? '').trim();
    if (imageUrl.isEmpty) {
      // Provide a fallback placeholder if the URL is empty after trimming.
      imageUrl = 'https://i.pravatar.cc/150';
    }

    return DoctorProfile(
      id: (json['id'] as int).toString(),
      name: json['name'] as String? ?? 'اسم غير متوفر',
      specialty: json['specialty'] as String? ?? 'تخصص غير معروف',
      imageUrl: imageUrl, // Use the cleaned and validated URL.
      isVerified: json['is_verified'] as bool? ?? true,
      experienceYears: json['years_of_experience'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.0,
      isFollowed: json['is_followed'] as bool? ?? false,
      bookingSlots: parseSlots(availableSlots['booking_slots'] as List?),
      consultationSlots: parseSlots(
        availableSlots['consultation_slots'] as List?,
      ),
      type: json['type'] as String?,
    );
  }

  DoctorProfile copyWith({
    String? id,
    String? name,
    String? specialty,
    String? imageUrl,
    bool? isVerified,
    int? experienceYears,
    double? rating,
    bool? isFollowed,
    List<TimeSlot>? bookingSlots,
    List<TimeSlot>? consultationSlots,
    String? type,
  }) {
    return DoctorProfile(
      id: id ?? this.id,
      name: name ?? this.name,
      specialty: specialty ?? this.specialty,
      imageUrl: imageUrl ?? this.imageUrl,
      isVerified: isVerified ?? this.isVerified,
      experienceYears: experienceYears ?? this.experienceYears,
      rating: rating ?? this.rating,
      isFollowed: isFollowed ?? this.isFollowed,
      bookingSlots: bookingSlots ?? this.bookingSlots,
      consultationSlots: consultationSlots ?? this.consultationSlots,
      type: type ?? this.type,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        specialty,
        imageUrl,
        isVerified,
        experienceYears,
        rating,
        isFollowed,
        bookingSlots,
        consultationSlots,
        type,
      ];
}
