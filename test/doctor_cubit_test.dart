import 'package:flutter_test/flutter_test.dart';
import 'package:pamlab/logic/cubits/doctor_cubit.dart';
import 'package:pamlab/logic/cubits/doctor_state.dart';

import 'test_support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late MemoryStorage storage;
  late DoctorCubit cubit;
  final now = DateTime(2026, 10, 6, 12);
  DoctorCubit create() => DoctorCubit(
    repository: apiRepository(),
    storage: storage,
    now: () => now,
  );
  setUp(() async {
    storage = MemoryStorage();
    cubit = create();
    await cubit.fetchAppData();
  });
  tearDown(() async {
    await cubit.close();
  });
  DoctorSuccess data() => cubit.state as DoctorSuccess;

  test('catalog uses only feed entries and preserves missing fields', () {
    expect(data().allDoctors.map((doctor) => doctor.id), [
      'doctor-001',
      'doctor-002',
    ]);
    expect(data().allDoctors.first.price, isNull);
    expect(data().allDoctors.first.rating, isNull);
    expect(data().allDoctors.first.bio, isEmpty);
    cubit.searchDoctors('Sigrid Port');
    expect(data().filteredDoctors.single.id, 'doctor-002');
  });

  test('books at arbitrary minute and persists appointments, favorites and profile across restart', () async {
    final doctor = data().allDoctors.first;
    final time = DateTime(2027, 1, 3, 23, 57);
    await cubit.addAppointment(doctor: doctor, dateTime: time, notes: 'Notiță');
    await cubit.toggleFavorite(doctor.id);
    await cubit.updateProfile('Valentin');
    final restarted = create();
    await restarted.fetchAppData();
    final restored = restarted.state as DoctorSuccess;
    expect(restored.user.name, 'Valentin');
    expect(restored.allDoctors.first.isFavorite, !doctor.isFavorite);
    expect(restored.userAppointments.single.dateTime, time);
    expect(restored.userAppointments.single.time, '23:57');
    expect(restored.userAppointments.single.notes, 'Notiță');
    await restarted.close();
  });

  test(
    'empty search preserves agenda and favorites and filters reset correctly',
    () async {
      await cubit.addAppointment(
        doctor: data().allDoctors.first,
        dateTime: DateTime(2026, 10, 7, 0, 1),
      );
      cubit.searchDoctors('no-such-doctor');
      expect(data().filteredDoctors, isEmpty);
      expect(data().allDoctors, isNotEmpty);
      expect(data().userAppointments, hasLength(1));
      await cubit.toggleFavorite(data().allDoctors.first.id);
      expect(data().filteredDoctors, isEmpty);
      cubit.resetFilters();
      expect(data().filteredDoctors.length, data().allDoctors.length);
      cubit.filterByCategory('Dental Specialist');
      expect(data().filteredDoctors.single.specialty, 'Dental Specialist');
    },
  );

  test('reschedules, prevents past dates and conflicting bookings, retains cancellations', () async {
    final doctor = data().allDoctors.first;
    final time = DateTime(2026, 10, 10, 0, 0);
    await expectLater(
      cubit.addAppointment(doctor: doctor, dateTime: now),
      throwsArgumentError,
    );
    await cubit.addAppointment(doctor: doctor, dateTime: time);
    await expectLater(
      cubit.addAppointment(doctor: doctor, dateTime: time),
      throwsArgumentError,
    );
    final id = data().userAppointments.single.id;
    await cubit.updateAppointmentDateTime(
      appointmentId: id,
      newDateTime: time.add(const Duration(minutes: 17)),
      notes: 'Actualizat',
    );
    expect(data().userAppointments.single.time, '00:17');
    await cubit.cancelAppointment(id);
    await cubit.refreshAppData();
    expect(data().userAppointments.single.status, 'Cancelled');
    await expectLater(
      cubit.updateAppointmentDateTime(appointmentId: id, newDateTime: time),
      throwsArgumentError,
    );
    await cubit.addAppointment(doctor: doctor, dateTime: time);
    expect(data().userAppointments, hasLength(2));
  });

  test('failed storage write does not show a booking as saved', () async {
    storage.failWrites = true;
    await expectLater(
      cubit.addAppointment(
        doctor: data().allDoctors.first,
        dateTime: DateTime(2026, 10, 7),
      ),
      throwsException,
    );
    expect(data().userAppointments, isEmpty);
    storage.failWrites = false;
    await cubit.addAppointment(
      doctor: data().allDoctors.first,
      dateTime: DateTime(2026, 10, 7),
    );
    expect(data().userAppointments, hasLength(1));
  });
}
