import 'package:flutter/material.dart';

class KelasModel {
  final String name;
  final String studentsCount;
  final IconData icon;
  final String? code;
  final String? day;
  final String? startTime;
  final String? endTime;
  final String? room;

  const KelasModel({
    required this.name,
    required this.studentsCount,
    required this.icon,
    this.code,
    this.day,
    this.startTime,
    this.endTime,
    this.room,
  });
}
