import 'package:equatable/equatable.dart';
import 'doctor_model.dart';

class UserDataModel extends Equatable {
  final String name;
  final String greeting;
  final String subtitle;
  final String avatarUrl;

  const UserDataModel({
    required this.name,
    required this.greeting,
    required this.subtitle,
    required this.avatarUrl,
  });

  factory UserDataModel.fromJson(Map<String, dynamic> json) {
    return UserDataModel(
      name: json['name'] as String? ?? 'Jonathan',
      greeting: json['greeting'] as String? ?? 'Hi, Jonathan',
      subtitle: json['subtitle'] as String? ?? 'May you always be healthy!',
      avatarUrl: json['avatarUrl'] as String? ?? 'assets/images/89fe31c79df8fb6bbfd99db1cb18960fb1e8e0e1.jpg',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'greeting': greeting,
      'subtitle': subtitle,
      'avatarUrl': avatarUrl,
    };
  }

  @override
  List<Object?> get props => [name, greeting, subtitle, avatarUrl];
}

class HealthServiceModel extends Equatable {
  final String id;
  final String name;
  final String iconUrl;

  const HealthServiceModel({
    required this.id,
    required this.name,
    required this.iconUrl,
  });

  factory HealthServiceModel.fromJson(Map<String, dynamic> json) {
    return HealthServiceModel(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      iconUrl: json['iconUrl'] as String? ?? '',
    );
  }

  @override
  List<Object?> get props => [id, name, iconUrl];
}

class AppointmentInfoModel extends Equatable {
  final String title;
  final String date;
  final String time;
  final String doctorName;
  final String doctorSpecialty;
  final String doctorAvatarUrl;

  const AppointmentInfoModel({
    required this.title,
    required this.date,
    required this.time,
    required this.doctorName,
    required this.doctorSpecialty,
    required this.doctorAvatarUrl,
  });

  factory AppointmentInfoModel.fromJson(Map<String, dynamic> json) {
    final doc = (json['doctor'] as Map<String, dynamic>?) ?? {};
    return AppointmentInfoModel(
      title: json['title'] as String? ?? 'Appointment',
      date: json['date'] as String? ?? '22 October, 2023',
      time: json['time'] as String? ?? '08:00 AM - 10.30 AM',
      doctorName: doc['name'] as String? ?? 'Dr. Richar Kandowen',
      doctorSpecialty: doc['specialty'] as String? ?? 'Child Specialist',
      doctorAvatarUrl: doc['avatarUrl'] as String? ?? 'assets/images/b2c4a43f717774019abce168bbc9c64bd993fc03.jpg',
    );
  }

  @override
  List<Object?> get props => [
        title,
        date,
        time,
        doctorName,
        doctorSpecialty,
        doctorAvatarUrl,
      ];
}

class SlotModel extends Equatable {
  final String id;
  final String label;
  final bool selected;

  const SlotModel({
    required this.id,
    required this.label,
    required this.selected,
  });

  factory SlotModel.fromJson(Map<String, dynamic> json) {
    return SlotModel(
      id: json['id'] as String? ?? '',
      label: json['label'] as String? ?? '',
      selected: json['selected'] as bool? ?? false,
    );
  }

  @override
  List<Object?> get props => [id, label, selected];
}

class AppointmentDetailsConfigModel extends Equatable {
  final String title;
  final String doctorName;
  final String clinic;
  final String avatarUrl;
  final bool messageAction;
  final bool callAction;
  final bool videoCallAction;
  final String paymentFormatted;
  final double paymentAmount;
  final String detailsDescription;
  final List<SlotModel> workingHoursSlots;
  final List<SlotModel> dateSlots;
  final String bookAppointmentLabel;

  const AppointmentDetailsConfigModel({
    required this.title,
    required this.doctorName,
    required this.clinic,
    required this.avatarUrl,
    required this.messageAction,
    required this.callAction,
    required this.videoCallAction,
    required this.paymentFormatted,
    required this.paymentAmount,
    required this.detailsDescription,
    required this.workingHoursSlots,
    required this.dateSlots,
    required this.bookAppointmentLabel,
  });

  factory AppointmentDetailsConfigModel.fromJson(Map<String, dynamic> json) {
    final doc = (json['doctor'] as Map<String, dynamic>?) ?? {};
    final actions = (doc['actions'] as Map<String, dynamic>?) ?? {};
    final payment = (json['payment'] as Map<String, dynamic>?) ?? {};
    final details = (json['details'] as Map<String, dynamic>?) ?? {};
    final workingHours = (json['workingHours'] as Map<String, dynamic>?) ?? {};
    final dateObj = (json['date'] as Map<String, dynamic>?) ?? {};
    final mainActions = (json['actions'] as Map<String, dynamic>?) ?? {};
    final bookBtn = (mainActions['bookAppointment'] as Map<String, dynamic>?) ?? {};

    final whSlots = (workingHours['slots'] as List<dynamic>? ?? [])
        .map((s) => SlotModel.fromJson(s as Map<String, dynamic>))
        .toList();

    final dSlots = (dateObj['slots'] as List<dynamic>? ?? [])
        .map((s) => SlotModel.fromJson(s as Map<String, dynamic>))
        .toList();

    return AppointmentDetailsConfigModel(
      title: json['title'] as String? ?? 'Appointment',
      doctorName: doc['name'] as String? ?? 'Dr.Upul',
      clinic: doc['clinic'] as String? ?? 'Denteeth',
      avatarUrl: doc['avatarUrl'] as String? ?? 'assets/images/0d01f62d10f29d24592d4ac42bca6bdcccc3767a.jpg',
      messageAction: actions['message'] as bool? ?? true,
      callAction: actions['call'] as bool? ?? true,
      videoCallAction: actions['videoCall'] as bool? ?? true,
      paymentFormatted: payment['formatted'] as String? ?? '\$120.00',
      paymentAmount: (payment['amount'] as num? ?? 120.0).toDouble(),
      detailsDescription: details['description'] as String? ?? 'Worem ipsum dolor sit amet...',
      workingHoursSlots: whSlots,
      dateSlots: dSlots,
      bookAppointmentLabel: bookBtn['label'] as String? ?? 'Book an Appointment',
    );
  }

  @override
  List<Object?> get props => [
        title,
        doctorName,
        clinic,
        avatarUrl,
        messageAction,
        callAction,
        videoCallAction,
        paymentFormatted,
        paymentAmount,
        detailsDescription,
        workingHoursSlots,
        dateSlots,
        bookAppointmentLabel,
      ];
}

class AppDataResponse extends Equatable {
  final UserDataModel user;
  final AppointmentInfoModel appointment;
  final List<HealthServiceModel> healthServices;
  final List<DoctorModel> doctors;
  final AppointmentDetailsConfigModel? appointmentDetails;

  const AppDataResponse({
    required this.user,
    required this.appointment,
    required this.healthServices,
    required this.doctors,
    this.appointmentDetails,
  });

  @override
  List<Object?> get props => [user, appointment, healthServices, doctors, appointmentDetails];
}
