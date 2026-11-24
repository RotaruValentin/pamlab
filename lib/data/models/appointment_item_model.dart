import 'package:equatable/equatable.dart';

class AppointmentItemModel extends Equatable {
  final String id;
  final String doctorId;
  final String doctorName;
  final String doctorSpecialty;
  final String doctorAvatarUrl;
  final String date;
  final String time;
  final DateTime dateTime;
  final String status;
  final String priceFormatted;
  final String notes;

  const AppointmentItemModel({
    required this.id,
    required this.doctorId,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.doctorAvatarUrl,
    required this.date,
    required this.time,
    required this.dateTime,
    this.status = 'Upcoming',
    required this.priceFormatted,
    this.notes = '',
  });

  AppointmentItemModel copyWith({
    String? id,
    String? doctorId,
    String? doctorName,
    String? doctorSpecialty,
    String? doctorAvatarUrl,
    String? date,
    String? time,
    DateTime? dateTime,
    String? status,
    String? priceFormatted,
    String? notes,
  }) {
    return AppointmentItemModel(
      id: id ?? this.id,
      doctorId: doctorId ?? this.doctorId,
      doctorName: doctorName ?? this.doctorName,
      doctorSpecialty: doctorSpecialty ?? this.doctorSpecialty,
      doctorAvatarUrl: doctorAvatarUrl ?? this.doctorAvatarUrl,
      date: date ?? this.date,
      time: time ?? this.time,
      dateTime: dateTime ?? this.dateTime,
      status: status ?? this.status,
      priceFormatted: priceFormatted ?? this.priceFormatted,
      notes: notes ?? this.notes,
    );
  }

  factory AppointmentItemModel.fromJson(Map<String, dynamic> json) {
    return AppointmentItemModel(
      id: json['id'] as String,
      doctorId: json['doctorId'] as String,
      doctorName: json['doctorName'] as String,
      doctorSpecialty: json['doctorSpecialty'] as String,
      doctorAvatarUrl: json['doctorAvatarUrl'] as String,
      date: json['date'] as String,
      time: json['time'] as String,
      dateTime: DateTime.parse(json['dateTime'] as String),
      status: json['status'] as String? ?? 'Upcoming',
      priceFormatted: json['priceFormatted'] as String,
      notes: json['notes'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'doctorId': doctorId,
      'doctorName': doctorName,
      'doctorSpecialty': doctorSpecialty,
      'doctorAvatarUrl': doctorAvatarUrl,
      'date': date,
      'time': time,
      'dateTime': dateTime.toIso8601String(),
      'status': status,
      'priceFormatted': priceFormatted,
      'notes': notes,
    };
  }

  @override
  List<Object?> get props => [
        id,
        doctorId,
        doctorName,
        doctorSpecialty,
        doctorAvatarUrl,
        date,
        time,
        dateTime,
        status,
        priceFormatted,
        notes,
      ];
}
