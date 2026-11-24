import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../../core/network/api_client.dart';
import '../models/app_data_model.dart';
import '../models/doctor_model.dart';

abstract class DoctorRemoteDataSource {
  Future<AppDataResponse> fetchFeed();
  Future<AppointmentDetailsConfigModel> fetchDetails();
}

class DoctorRemoteDataSourceImpl implements DoctorRemoteDataSource {
  final ApiClient apiClient;

  DoctorRemoteDataSourceImpl({ApiClient? client})
      : apiClient = client ?? ApiClient();

  @override
  Future<AppDataResponse> fetchFeed() async {
    Map<String, dynamic> jsonMap;
    try {
      // 1. Preluare date din REST API via HTTP Protocol
      jsonMap = await apiClient.getJson(AppConstants.feedUrl);
    } catch (_) {
      // 2. Fallback local în caz că rețeaua/serverul Render este în mod Sleep sau offline
      try {
        final String localStr = await rootBundle.loadString(AppConstants.jsonAssetPath);
        jsonMap = json.decode(localStr) as Map<String, dynamic>;
      } catch (e) {
        jsonMap = _fallbackJson;
      }
    }

    final homeScreen = jsonMap['homeScreen'] as Map<String, dynamic>? ?? jsonMap;

    final user = homeScreen['user'] != null
        ? UserDataModel.fromJson(homeScreen['user'] as Map<String, dynamic>)
        : const UserDataModel(
            name: 'Jonathan',
            greeting: 'Hi, Jonathan',
            subtitle: 'May you always be healthy!',
            avatarUrl: 'assets/images/89fe31c79df8fb6bbfd99db1cb18960fb1e8e0e1.jpg',
          );

    final appointment = homeScreen['appointment'] != null
        ? AppointmentInfoModel.fromJson(homeScreen['appointment'] as Map<String, dynamic>)
        : const AppointmentInfoModel(
            title: 'Appointment',
            date: '22 October, 2023',
            time: '08:00 AM - 10.30 AM',
            doctorName: 'Dr. Richar Kandowen',
            doctorSpecialty: 'Child Specialist',
            doctorAvatarUrl: 'assets/images/b2c4a43f717774019abce168bbc9c64bd993fc03.jpg',
          );

    final servicesList = homeScreen['healthServices'] != null
        ? (homeScreen['healthServices'] as List<dynamic>)
            .map((s) => HealthServiceModel.fromJson(s as Map<String, dynamic>))
            .toList()
        : [
            const HealthServiceModel(id: 'tooth', name: 'Tooth', iconUrl: 'tooth'),
            const HealthServiceModel(id: 'eye', name: 'Eye', iconUrl: 'eye'),
            const HealthServiceModel(id: 'lungs', name: 'Lungs', iconUrl: 'lungs'),
            const HealthServiceModel(id: 'ear', name: 'Ear', iconUrl: 'ear'),
          ];

    final rawDoctors = jsonMap['doctors'] ?? homeScreen['nearbyDoctors'] ?? _fallbackJson['doctors'];
    final doctorsList = (rawDoctors as List<dynamic>)
        .map((d) => DoctorModel.fromJson(d as Map<String, dynamic>))
        .toList();

    return AppDataResponse(
      user: user,
      appointment: appointment,
      healthServices: servicesList,
      doctors: doctorsList,
    );
  }

  @override
  Future<AppointmentDetailsConfigModel> fetchDetails() async {
    try {
      final jsonMap = await apiClient.getJson(AppConstants.detailsUrl);
      return AppointmentDetailsConfigModel.fromJson(jsonMap);
    } catch (_) {
      return const AppointmentDetailsConfigModel(
        title: 'Appointment',
        doctorName: 'Dr.Upul',
        clinic: 'Denteeth',
        avatarUrl: 'assets/images/0d01f62d10f29d24592d4ac42bca6bdcccc3767a.jpg',
        messageAction: true,
        callAction: true,
        videoCallAction: true,
        paymentFormatted: '\$120.00',
        paymentAmount: 120.0,
        detailsDescription: 'Worem ipsum dolor sit amet, consectetur adipiscing elit. Nunc vulputate leo et velit interdum, ac aliquet odio mattis.',
        workingHoursSlots: [],
        dateSlots: [],
        bookAppointmentLabel: 'Book an Appointment',
      );
    }
  }

  static final Map<String, dynamic> _fallbackJson = {
    "user": {
      "name": "Jonathan",
      "greeting": "Hi, Jonathan",
      "subtitle": "May you always be healthy!",
      "avatarUrl": "assets/images/89fe31c79df8fb6bbfd99db1cb18960fb1e8e0e1.jpg"
    },
    "appointment": {
      "title": "Appointment",
      "date": "22 October, 2023",
      "time": "08:00 AM - 10.30 AM",
      "doctor": {
        "name": "Dr. Richar Kandowen",
        "specialty": "Child Specialist",
        "avatarUrl": "assets/images/b2c4a43f717774019abce168bbc9c64bd993fc03.jpg"
      }
    },
    "healthServices": [
      {"id": "tooth", "name": "Tooth", "iconUrl": "tooth"},
      {"id": "eye", "name": "Eye", "iconUrl": "eye"},
      {"id": "lungs", "name": "Lungs", "iconUrl": "lungs"},
      {"id": "ear", "name": "Ear", "iconUrl": "ear"}
    ],
    "doctors": [
      {
        "id": "doctor-001",
        "name": "Dr. Emmly Lestiryno",
        "specialty": "General Practitioner",
        "location": "3167 Durgan Shores",
        "distance": "3167 Durgan Shores - 500M from you",
        "rating": 4.8,
        "price": 95.0,
        "formattedPrice": "\$95.00",
        "dateAdded": "2023-10-15",
        "avatarUrl": "assets/images/01f436c613286c966367ab1f69530875d55c8d0e.jpg",
        "isFavorite": false,
        "bio": "Experienced general practitioner."
      },
      {
        "id": "doctor-002",
        "name": "Dr. Sonja Litel",
        "specialty": "Dental Specialist",
        "location": "950 Sigrid Port",
        "distance": "950 Sigrid Port - 753M from you",
        "rating": 4.7,
        "price": 110.0,
        "formattedPrice": "\$110.00",
        "dateAdded": "2023-09-20",
        "avatarUrl": "assets/images/fabdb328af3c6b7a42a4d5d9073e19cfcca55f35.jpg",
        "isFavorite": true,
        "bio": "Specialist in dental surgery."
      }
    ]
  };
}
