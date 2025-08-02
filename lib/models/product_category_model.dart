import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';

class ProductCategory extends Equatable {
  final String id;
  final String name;
  final IconData
  iconData; // Using IconData for now, can be replaced with SVG path

  const ProductCategory({
    required this.id,
    required this.name,
    required this.iconData,
  });

  @override
  List<Object?> get props => [id, name, iconData];
}
