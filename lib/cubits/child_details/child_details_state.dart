import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:muhjaaa/models/baby_info_model.dart';

// MODIFIED: Added updateSuccess status
enum ChildDetailsStatus {
  initial,
  loading,
  success,
  failure,
  updating,
  updateSuccess,
}

class ChildDetailsState extends Equatable {
  final ChildDetailsStatus status;
  final BabyInfoModel? childInfo;
  final String? errorMessage;
  final bool isEditing;

  const ChildDetailsState({
    this.status = ChildDetailsStatus.initial,
    this.childInfo,
    this.errorMessage,
    this.isEditing = false,
  });

  ChildDetailsState copyWith({
    ChildDetailsStatus? status,
    BabyInfoModel? childInfo,
    String? errorMessage,
    bool? isEditing,
  }) {
    return ChildDetailsState(
      status: status ?? this.status,
      childInfo: childInfo ?? this.childInfo,
      errorMessage: errorMessage ?? this.errorMessage,
      isEditing: isEditing ?? this.isEditing,
    );
  }

  @override
  List<Object?> get props => [status, childInfo, errorMessage, isEditing];
}
