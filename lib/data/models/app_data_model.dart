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
      name: json['name'] as String,
      greeting: json['greeting'] as String? ?? '',
      subtitle: json['subtitle'] as String? ?? '',
      avatarUrl: json['avatarUrl'] as String? ?? '',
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
      date: json['date'] as String? ?? '',
      time: json['time'] as String? ?? '',
      doctorName: doc['name'] as String? ?? '',
      doctorSpecialty: doc['specialty'] as String? ?? '',
      doctorAvatarUrl: doc['avatarUrl'] as String? ?? '',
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
  final double? paymentAmount;
  final String paymentLabel;
  final String detailsTitle;
  final String workingHoursTitle;
  final String dateTitle;
  final String detailsDescription;
  final List<SlotModel> workingHoursSlots;
  final List<SlotModel> dateSlots;
  final String bookAppointmentLabel;
  final bool bookingEnabled;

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
    required this.paymentLabel,
    required this.detailsTitle,
    required this.workingHoursTitle,
    required this.dateTitle,
    required this.detailsDescription,
    required this.workingHoursSlots,
    required this.dateSlots,
    required this.bookAppointmentLabel,
    required this.bookingEnabled,
  });

  factory AppointmentDetailsConfigModel.fromJson(Map<String, dynamic> json) {
    final doc = (json['doctor'] as Map<String, dynamic>?) ?? {};
    final actions = (doc['actions'] as Map<String, dynamic>?) ?? {};
    final payment = (json['payment'] as Map<String, dynamic>?) ?? {};
    final details = (json['details'] as Map<String, dynamic>?) ?? {};
    final workingHours = (json['workingHours'] as Map<String, dynamic>?) ?? {};
    final dateObj = (json['date'] as Map<String, dynamic>?) ?? {};
    final mainActions = (json['actions'] as Map<String, dynamic>?) ?? {};
    final bookBtn =
        (mainActions['bookAppointment'] as Map<String, dynamic>?) ?? {};

    final whSlots = (workingHours['slots'] as List<dynamic>? ?? [])
        .map((s) => SlotModel.fromJson(s as Map<String, dynamic>))
        .toList();

    final dSlots = (dateObj['slots'] as List<dynamic>? ?? [])
        .map((s) => SlotModel.fromJson(s as Map<String, dynamic>))
        .toList();

    return AppointmentDetailsConfigModel(
      title: json['title'] as String? ?? 'Appointment',
      doctorName: doc['name'] as String,
      clinic: doc['clinic'] as String? ?? '',
      avatarUrl: doc['avatarUrl'] as String? ?? '',
      messageAction: actions['message'] as bool? ?? false,
      callAction: actions['call'] as bool? ?? false,
      videoCallAction: actions['videoCall'] as bool? ?? false,
      paymentFormatted: payment['formatted'] as String? ?? '',
      paymentAmount: (payment['amount'] as num?)?.toDouble(),
      paymentLabel: payment['label'] as String? ?? 'Payment',
      detailsTitle: details['title'] as String? ?? 'Details',
      workingHoursTitle: workingHours['title'] as String? ?? 'Working Hours',
      dateTitle: dateObj['title'] as String? ?? 'Date',
      detailsDescription: details['description'] as String? ?? '',
      workingHoursSlots: whSlots,
      dateSlots: dSlots,
      bookAppointmentLabel:
          bookBtn['label'] as String? ?? 'Book an Appointment',
      bookingEnabled: bookBtn['enabled'] as bool? ?? false,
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
    paymentLabel,
    detailsTitle,
    workingHoursTitle,
    dateTitle,
    detailsDescription,
    workingHoursSlots,
    dateSlots,
    bookAppointmentLabel,
    bookingEnabled,
  ];
}

class AppDataResponse extends Equatable {
  final UserDataModel user;
  final AppointmentInfoModel appointment;
  final List<HealthServiceModel> healthServices;
  final List<DoctorModel> doctors;
  final String? searchHint;
  final AppointmentDetailsConfigModel? appointmentDetails;

  const AppDataResponse({
    required this.user,
    required this.appointment,
    required this.healthServices,
    required this.doctors,
    this.searchHint,
    this.appointmentDetails,
  });

  @override
  List<Object?> get props => [
    user,
    appointment,
    healthServices,
    doctors,
    searchHint,
    appointmentDetails,
  ];
}
