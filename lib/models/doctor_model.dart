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

  // ✅ THE FIX: We now only have one list of slots, to match the real API response.
  final List<TimeSlot> availableSlots;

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
    required this.availableSlots,
    this.type,
  });

  // ✅ This factory now correctly parses the simple list of slots from the API.
  factory DoctorProfile.fromJson(Map<String, dynamic> json) {
    List<TimeSlot> parsedSlots = [];
    if (json['available_slots'] is List) {
      parsedSlots = (json['available_slots'] as List)
          .map((data) => TimeSlot.fromJson(data as Map<String, dynamic>))
          .toList();
    }

    String imageUrl =
        json['image_url'] as String? ?? 'https://i.pravatar.cc/150';

    return DoctorProfile(
      id: (json['id'] as int).toString(),
      name: json['name'] as String? ?? 'اسم غير متوفر',
      specialty: json['specialty'] as String? ?? 'تخصص غير معروف',
      imageUrl: imageUrl.trim(),
      isVerified: json['is_verified'] as bool? ?? true,
      experienceYears: json['years_of_experience'] as int? ?? 0,
      rating: (json['rating'] as num?)?.toDouble() ?? 4.0,
      isFollowed: json['is_followed'] as bool? ?? false,
      availableSlots: parsedSlots,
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
    List<TimeSlot>? availableSlots,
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
      availableSlots: availableSlots ?? this.availableSlots,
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
    availableSlots,
    type,
  ];
}
