import 'dart:convert';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';
import '../models/app_data_model.dart';
import '../models/doctor_model.dart';

abstract class DoctorLocalDataSource {
  Future<AppDataResponse> loadAppData();
}

class DoctorLocalDataSourceImpl implements DoctorLocalDataSource {
  @override
  Future<AppDataResponse> loadAppData() async {
    Map<String, dynamic> jsonMap;
    try {
      final String response = await rootBundle.loadString(AppConstants.jsonAssetPath);
      jsonMap = json.decode(response) as Map<String, dynamic>;
    } catch (_) {
      // Fallback pentru mediul de unit test dacă rootBundle nu este disponibil
      jsonMap = _defaultFallbackJson;
    }

    final homeScreen = jsonMap['homeScreen'] as Map<String, dynamic>? ?? {};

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

    final RawDoctors = jsonMap['doctors'] ?? homeScreen['nearbyDoctors'] ?? _defaultFallbackJson['doctors'];
    final doctorsList = (RawDoctors as List<dynamic>)
        .map((d) => DoctorModel.fromJson(d as Map<String, dynamic>))
        .toList();

    final appDetailsRaw = jsonMap['appointmentDetails'] as Map<String, dynamic>?;
    final appDetailsConfig = appDetailsRaw != null
        ? AppointmentDetailsConfigModel.fromJson(appDetailsRaw)
        : null;

    return AppDataResponse(
      user: user,
      appointment: appointment,
      healthServices: servicesList,
      doctors: doctorsList,
      appointmentDetails: appDetailsConfig,
    );
  }

  static final Map<String, dynamic> _defaultFallbackJson = {
    "homeScreen": {
      "user": {
        "name": "Jonathan",
        "greeting": "Hi, Jonathan",
        "subtitle": "May you always be healthy!",
        "avatarUrl": "assets/images/89fe31c79df8fb6bbfd99db1cb18960fb1e8e0e1.jpg"
      },
      "notifications": {
        "hasUnread": true
      },
      "search": {
        "hint": "Search something"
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
      ]
    },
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
      },
      {
        "id": "doctor-003",
        "name": "Dr.Upul",
        "specialty": "Dental Specialist",
        "location": "Central Clinic, City",
        "distance": "300M from you",
        "rating": 4.9,
        "price": 120.0,
        "formattedPrice": "\$120.00",
        "dateAdded": "2023-11-01",
        "avatarUrl": "assets/images/0d01f62d10f29d24592d4ac42bca6bdcccc3767a.jpg",
        "isFavorite": false,
        "bio": "Dental specialist."
      },
      {
        "id": "doctor-004",
        "name": "Dr. Richar Kandowen",
        "specialty": "Child Specialist",
        "location": "Pediatric Care Center",
        "distance": "1.2KM from you",
        "rating": 4.9,
        "price": 130.0,
        "formattedPrice": "\$130.00",
        "dateAdded": "2023-08-12",
        "avatarUrl": "assets/images/b2c4a43f717774019abce168bbc9c64bd993fc03.jpg",
        "isFavorite": true,
        "bio": "Passionate pediatrician."
      },
      {
        "id": "doctor-005",
        "name": "Dr. Marcus Vance",
        "specialty": "Cardiologist",
        "location": "Heart Health Institute",
        "distance": "1.5KM from you",
        "rating": 4.9,
        "price": 150.0,
        "formattedPrice": "\$150.00",
        "dateAdded": "2023-10-05",
        "avatarUrl": "https://images.unsplash.com/photo-1622253692010-333f2da6031d?auto=format&fit=crop&w=400&q=80",
        "isFavorite": false,
        "bio": "Senior cardiologist."
      },
      {
        "id": "doctor-006",
        "name": "Dr. Elena Rostova",
        "specialty": "Dermatologist",
        "location": "Skin Care Clinic",
        "distance": "800M from you",
        "rating": 4.8,
        "price": 105.0,
        "formattedPrice": "\$105.00",
        "dateAdded": "2023-07-22",
        "avatarUrl": "https://images.unsplash.com/photo-1594824813571-27a3f061ed0c?auto=format&fit=crop&w=400&q=80",
        "isFavorite": false,
        "bio": "Expert dermatologist."
      },
      {
        "id": "doctor-007",
        "name": "Dr. James Wilson",
        "specialty": "Neurologist",
        "location": "Neuroscience Center",
        "distance": "2.1KM from you",
        "rating": 4.7,
        "price": 160.0,
        "formattedPrice": "\$160.00",
        "dateAdded": "2023-09-18",
        "avatarUrl": "https://images.unsplash.com/photo-1537368910025-700350fe46c7?auto=format&fit=crop&w=400&q=80",
        "isFavorite": false,
        "bio": "Board-certified neurologist."
      },
      {
        "id": "doctor-008",
        "name": "Dr. Sophia Martinez",
        "specialty": "General Practitioner",
        "location": "Family Health Plaza",
        "distance": "400M from you",
        "rating": 4.6,
        "price": 90.0,
        "formattedPrice": "\$90.00",
        "dateAdded": "2023-10-28",
        "avatarUrl": "https://images.unsplash.com/photo-1551836022-d5d88e9218df?auto=format&fit=crop&w=400&q=80",
        "isFavorite": false,
        "bio": "Family physician."
      },
      {
        "id": "doctor-009",
        "name": "Dr. Arthur Pendelton",
        "specialty": "Orthopedic",
        "location": "Bone & Joint Center",
        "distance": "1.8KM from you",
        "rating": 4.8,
        "price": 140.0,
        "formattedPrice": "\$140.00",
        "dateAdded": "2023-06-14",
        "avatarUrl": "https://images.unsplash.com/photo-1582750433449-648ed127bb54?auto=format&fit=crop&w=400&q=80",
        "isFavorite": false,
        "bio": "Orthopedic surgeon."
      },
      {
        "id": "doctor-010",
        "name": "Dr. Maya Lin",
        "specialty": "Ophthalmologist",
        "location": "Vision Care Institute",
        "distance": "600M from you",
        "rating": 4.9,
        "price": 115.0,
        "formattedPrice": "\$115.00",
        "dateAdded": "2023-11-10",
        "avatarUrl": "https://images.unsplash.com/photo-1573496359142-b8d87734a5a2?auto=format&fit=crop&w=400&q=80",
        "isFavorite": false,
        "bio": "Eye specialist."
      },
      {
        "id": "doctor-011",
        "name": "Dr. David Kim",
        "specialty": "Child Specialist",
        "location": "Pediatric Wellness Hub",
        "distance": "900M from you",
        "rating": 4.7,
        "price": 125.0,
        "formattedPrice": "\$125.00",
        "dateAdded": "2023-05-30",
        "avatarUrl": "https://images.unsplash.com/photo-1612349317150-e413f6a5b16d?auto=format&fit=crop&w=400&q=80",
        "isFavorite": false,
        "bio": "Kind and compassionate pediatrician."
      },
      {
        "id": "doctor-012",
        "name": "Dr. Olivia Bennett",
        "specialty": "Dental Specialist",
        "location": "Bright Smile Clinic",
        "distance": "1.1KM from you",
        "rating": 4.8,
        "price": 120.0,
        "formattedPrice": "\$120.00",
        "dateAdded": "2023-10-22",
        "avatarUrl": "https://images.unsplash.com/photo-1559839734-2b71ea197ec2?auto=format&fit=crop&w=400&q=80",
        "isFavorite": false,
        "bio": "Cosmetic and restorative dentist."
      },
      {
        "id": "doctor-013",
        "name": "Dr. Robert Chen",
        "specialty": "ENT Specialist",
        "location": "Ear Nose Throat Clinic",
        "distance": "700M from you",
        "rating": 4.6,
        "price": 110.0,
        "formattedPrice": "\$110.00",
        "dateAdded": "2023-08-05",
        "avatarUrl": "https://images.unsplash.com/photo-1500648767791-00dcc994a43e?auto=format&fit=crop&w=400&q=80",
        "isFavorite": false,
        "bio": "Otolaryngologist skilled in hearing."
      },
      {
        "id": "doctor-014",
        "name": "Dr. Hannah Abbott",
        "specialty": "General Practitioner",
        "location": "Metro Health Clinic",
        "distance": "1.3KM from you",
        "rating": 4.7,
        "price": 95.0,
        "formattedPrice": "\$95.00",
        "dateAdded": "2023-07-19",
        "avatarUrl": "https://images.unsplash.com/photo-1544005313-94ddf0286df2?auto=format&fit=crop&w=400&q=80",
        "isFavorite": false,
        "bio": "General physician."
      },
      {
        "id": "doctor-015",
        "name": "Dr. Liam O'Connor",
        "specialty": "Cardiologist",
        "location": "St. Jude Heart Center",
        "distance": "2.4KM from you",
        "rating": 4.9,
        "price": 170.0,
        "formattedPrice": "\$170.00",
        "dateAdded": "2023-09-02",
        "avatarUrl": "https://images.unsplash.com/photo-1507003211169-0a1dd7228f2d?auto=format&fit=crop&w=400&q=80",
        "isFavorite": false,
        "bio": "Leading interventional cardiologist."
      }
    ]
  };
}
