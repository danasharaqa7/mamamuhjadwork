import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

enum PaymentMethodType { card, on_delivery, apple_pay, google_pay, new_card }

class PaymentMethod extends Equatable {
  final String id;
  final PaymentMethodType type;
  final String title;
  final IconData iconData;
  final String? details; // e.g., "Visa **** 6246"

  const PaymentMethod({
    required this.id,
    required this.type,
    required this.title,
    required this.iconData,
    this.details,
  });

  @override
  List<Object?> get props => [id, type, title, iconData, details];
}
