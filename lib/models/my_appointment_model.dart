// lib/models/my_appointment_model.dart

import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

class MyAppointment extends Equatable {
  final int id;
  final int doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final String date;
  final String time;
  final String? meetLink;
  // ✅ This field is added to match the API response
  final String? doctorImageUrl;

  const MyAppointment({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.date,
    required this.time,
    this.meetLink,
    this.doctorImageUrl,
  });

  // ✅ The fromJson factory is updated to handle all fields correctly.
  factory MyAppointment.fromJson(Map<String, dynamic> json) {
    return MyAppointment(
      id: json['id'] as int,
      // The API sends a 'doctor' field which is the ID.
      doctorId: json['doctor'] as int? ?? 0,
      doctorName: json['doctor_name'] as String,
      doctorSpecialty: json['doctor_specialty'] as String,
      date: json['date'] as String,
      // The API sends time with seconds, so we take the first 5 characters (HH:mm)
      time: (json['time'] as String? ?? '').substring(0, 5),
      meetLink: json['meet_link'] as String?,
      // We now parse the doctor's image URL.
      doctorImageUrl: json['doctor_image_url'] as String?,
    );
  }

  // This helper formats the time for display (e.g., "9:00 AM")
  String get displayTime {
    try {
      final parsedTime = DateFormat('HH:mm').parse(time);
      return DateFormat('h:mm a', 'ar').format(parsedTime);
    } catch (e) {
      return time;
    }
  }

  @override
  List<Object?> get props => [
        id,
        doctorId,
        doctorName,
        doctorSpecialty,
        date,
        time,
        meetLink,
        doctorImageUrl,
      ];
}
