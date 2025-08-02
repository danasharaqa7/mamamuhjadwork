import 'package:equatable/equatable.dart';
import 'package:intl/intl.dart';

enum Gender { male, female, unknown }

class BabyInfoModel extends Equatable {
  final int? id;
  final String name;
  final Gender gender;
  final double? heightCm;
  final double? weightKg;
  final String? bloodType;
  final DateTime? birthDate;
  final bool hasSpecialCondition;

  const BabyInfoModel({
    this.id,
    this.name = '',
    this.gender = Gender.unknown,
    this.heightCm,
    this.weightKg,
    this.bloodType,
    this.birthDate,
    this.hasSpecialCondition = false,
  });

  factory BabyInfoModel.fromJson(Map<String, dynamic> json) {
    T? tryParse<T>(dynamic value) {
      if (value is T) {
        return value;
      }
      return null;
    }

    int? parsedId;
    if (json['id'] is int) {
      parsedId = json['id'];
    } else if (json['id'] is String) {
      parsedId = int.tryParse(json['id']);
    }

    Gender parsedGender = Gender.unknown;
    final genderString = tryParse<String>(json['gender']);
    if (genderString == 'أنثى') {
      parsedGender = Gender.female;
    } else if (genderString == 'ذكر') {
      parsedGender = Gender.male;
    }

    DateTime? parsedBirthDate;
    final dateString = tryParse<String>(json['birth_date']);
    if (dateString != null) {
      parsedBirthDate = DateTime.tryParse(dateString);
    }

    // --- FIX: ROBUST PARSING FOR NUMERIC VALUES (HANDLES NUM OR STRING) ---
    double? parsedWeight;
    if (json['weight_kg'] is num) {
      parsedWeight = (json['weight_kg'] as num).toDouble();
    } else if (json['weight_kg'] is String) {
      parsedWeight = double.tryParse(json['weight_kg']);
    }

    double? parsedHeight;
    if (json['height_cm'] is num) {
      parsedHeight = (json['height_cm'] as num).toDouble();
    } else if (json['height_cm'] is String) {
      parsedHeight = double.tryParse(json['height_cm']);
    }
    // --- END OF FIX ---

    return BabyInfoModel(
      id: parsedId,
      name: tryParse<String>(json['name']) ?? '',
      gender: parsedGender,
      birthDate: parsedBirthDate,
      weightKg: parsedWeight,
      heightCm: parsedHeight,
      bloodType: tryParse<String>(json['blood_type']),
      hasSpecialCondition: tryParse<bool>(json['special_condition']) ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'gender': gender == Gender.female ? 'أنثى' : 'ذكر',
      'birth_date': birthDate != null
          ? DateFormat('yyyy-MM-dd').format(birthDate!)
          : null,
      'weight_kg': weightKg,
      'height_cm': heightCm,
      'blood_type': bloodType,
      'special_condition': hasSpecialCondition,
    };
  }

  BabyInfoModel copyWith({
    int? id,
    String? name,
    Gender? gender,
    double? heightCm,
    double? weightKg,
    String? bloodType,
    DateTime? birthDate,
    bool? hasSpecialCondition,
  }) {
    return BabyInfoModel(
      id: id ?? this.id,
      name: name ?? this.name,
      gender: gender ?? this.gender,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      bloodType: bloodType ?? this.bloodType,
      birthDate: birthDate ?? this.birthDate,
      hasSpecialCondition: hasSpecialCondition ?? this.hasSpecialCondition,
    );
  }

  @override
  List<Object?> get props => [
    id,
    name,
    gender,
    heightCm,
    weightKg,
    bloodType,
    birthDate,
    hasSpecialCondition,
  ];
}
