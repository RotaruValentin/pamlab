import 'package:flutter/material.dart';

class HealthService {
  final String id;
  final String title;
  final String iconType;
  final Color backgroundColor;

  const HealthService({
    required this.id,
    required this.title,
    required this.iconType,
    required this.backgroundColor,
  });
}

final List<HealthService> sampleHealthServices = [
  const HealthService(
    id: 'tooth',
    title: 'Tooth',
    iconType: 'tooth',
    backgroundColor: Color(0xFFFFF1F2),
  ),
  const HealthService(
    id: 'eye',
    title: 'Eye',
    iconType: 'eye',
    backgroundColor: Color(0xFFF0F9FF),
  ),
  const HealthService(
    id: 'lungs',
    title: 'Lungs',
    iconType: 'lungs',
    backgroundColor: Color(0xFFFFF7ED),
  ),
  const HealthService(
    id: 'ear',
    title: 'Ear',
    iconType: 'ear',
    backgroundColor: Color(0xFFFEF3C7),
  ),
];
