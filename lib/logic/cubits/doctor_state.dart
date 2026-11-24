import 'package:equatable/equatable.dart';
import '../../data/models/app_data_model.dart';
import '../../data/models/appointment_item_model.dart';
import '../../data/models/doctor_model.dart';

abstract class DoctorState extends Equatable {
  const DoctorState();

  @override
  List<Object?> get props => [];
}

class DoctorInitial extends DoctorState {}

class DoctorLoading extends DoctorState {}

class DoctorSuccess extends DoctorState {
  final UserDataModel user;
  final AppointmentInfoModel appointment;
  final List<HealthServiceModel> healthServices;
  final List<DoctorModel> allDoctors;
  final List<DoctorModel> filteredDoctors;
  final List<AppointmentItemModel> userAppointments;
  final AppointmentDetailsConfigModel? appointmentDetails;
  final String searchQuery;
  final String selectedCategory;
  final String selectedSort;

  const DoctorSuccess({
    required this.user,
    required this.appointment,
    required this.healthServices,
    required this.allDoctors,
    required this.filteredDoctors,
    required this.userAppointments,
    this.appointmentDetails,
    this.searchQuery = '',
    this.selectedCategory = 'Toate',
    this.selectedSort = 'rating_desc',
  });

  DoctorSuccess copyWith({
    UserDataModel? user,
    AppointmentInfoModel? appointment,
    List<HealthServiceModel>? healthServices,
    List<DoctorModel>? allDoctors,
    List<DoctorModel>? filteredDoctors,
    List<AppointmentItemModel>? userAppointments,
    AppointmentDetailsConfigModel? appointmentDetails,
    String? searchQuery,
    String? selectedCategory,
    String? selectedSort,
  }) {
    return DoctorSuccess(
      user: user ?? this.user,
      appointment: appointment ?? this.appointment,
      healthServices: healthServices ?? this.healthServices,
      allDoctors: allDoctors ?? this.allDoctors,
      filteredDoctors: filteredDoctors ?? this.filteredDoctors,
      userAppointments: userAppointments ?? this.userAppointments,
      appointmentDetails: appointmentDetails ?? this.appointmentDetails,
      searchQuery: searchQuery ?? this.searchQuery,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedSort: selectedSort ?? this.selectedSort,
    );
  }

  @override
  List<Object?> get props => [
        user,
        appointment,
        healthServices,
        allDoctors,
        filteredDoctors,
        userAppointments,
        appointmentDetails,
        searchQuery,
        selectedCategory,
        selectedSort,
      ];
}

class DoctorEmpty extends DoctorState {
  final String message;

  const DoctorEmpty({this.message = 'Niciun medic găsit pentru căutarea ta.'});

  @override
  List<Object?> get props => [message];
}

class DoctorError extends DoctorState {
  final String errorMessage;

  const DoctorError(this.errorMessage);

  @override
  List<Object?> get props => [errorMessage];
}
