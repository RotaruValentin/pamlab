import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:pamlab/core/network/api_client.dart';
import 'package:pamlab/data/datasources/doctor_remote_datasource.dart';
import 'package:pamlab/data/repositories/doctor_repository_impl.dart';
import 'package:pamlab/data/storage/app_storage.dart';
import 'package:pamlab/domain/repositories/doctor_repository.dart';

class MemoryStorage implements AppStorage {
  Map<String, dynamic>? data;
  bool failWrites = false;
  @override
  Future<Map<String, dynamic>?> read() async => data == null
      ? null
      : jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
  @override
  Future<void> write(Map<String, dynamic> data) async {
    if (failWrites) throw Exception('Disk unavailable');
    this.data = jsonDecode(jsonEncode(data)) as Map<String, dynamic>;
  }
}

DoctorRepository apiRepository({
  void Function(Uri uri)? onRequest,
  int Function(Uri uri)? statusFor,
}) {
  final client = MockClient((request) async {
    onRequest?.call(request.url);
    final status = statusFor?.call(request.url) ?? 200;
    final json = switch (request.url.path) {
      '/lab2026/v2/feed' => _feed,
      '/lab2026/v2/feed/details' => _details,
      _ => throw StateError('URL API neașteptat: ${request.url}'),
    };
    return http.Response(
      jsonEncode(json),
      status,
      headers: {'content-type': 'application/json; charset=utf-8'},
    );
  });
  return DoctorRepositoryImpl(
    remoteDataSource: DoctorRemoteDataSourceImpl(
      client: ApiClient(client: client),
    ),
  );
}

const _feed = {
  'user': {
    'name': 'Jonathan',
    'greeting': 'Hi, Jonathan',
    'subtitle': 'May you always be healthy!',
  },
  'search': {'hint': 'Search something'},
  'appointment': {
    'title': 'Appointment',
    'date': '22 October, 2023',
    'time': '08:00 AM - 10.30 AM',
    'doctor': {'name': 'Dr. Richar Kandowen', 'specialty': 'Child Specialist'},
  },
  'healthServices': [
    {'id': 'tooth', 'name': 'Tooth'},
  ],
  'nearbyDoctors': [
    {
      'id': 'doctor-001',
      'name': 'Dr. Emmly Lestiryno',
      'specialty': 'General Practitioner',
      'distance': '3167 Durgan Shores - 500M from you',
      'isFavorite': false,
    },
    {
      'id': 'doctor-002',
      'name': 'Dr. Sonja Litel',
      'specialty': 'Dental Specialist',
      'distance': '950 Sigrid Port - 753M from you',
      'isFavorite': true,
    },
  ],
};

const _details = {
  'title': 'Appointment',
  'doctor': {'name': 'Dr.Upul', 'clinic': 'Denteeth'},
  'payment': {'label': 'Payment', 'amount': 120.0, 'formatted': '\$120.00'},
  'details': {
    'title': 'Details',
    'description': 'Descriere transmisă de server.',
  },
  'workingHours': {
    'title': 'Working Hours',
    'slots': [
      {'id': '11am', 'label': '11.00 AM', 'selected': true},
    ],
  },
  'date': {
    'title': 'Date',
    'slots': [
      {'id': 'sun-4', 'label': 'Sun 4', 'selected': true},
    ],
  },
  'actions': {
    'bookAppointment': {'label': 'Book an Appointment', 'enabled': true},
  },
};
