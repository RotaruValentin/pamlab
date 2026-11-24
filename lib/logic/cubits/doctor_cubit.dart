import 'package:flutter_bloc/flutter_bloc.dart';
import '../../core/utils/appointment_format.dart';
import '../../data/datasources/doctor_local_datasource.dart';
import '../../data/models/app_data_model.dart';
import '../../data/models/appointment_item_model.dart';
import '../../data/models/doctor_model.dart';
import '../../data/storage/app_storage.dart';
import '../../domain/repositories/doctor_repository.dart';
import 'doctor_state.dart';

class DoctorCubit extends Cubit<DoctorState> {
  final DoctorRepository repository;
  final DoctorLocalDataSource? localDataSource;
  final AppStorage storage;
  final DateTime Function() _now;

  AppDataResponse? _appData;
  List<DoctorModel> _allDoctors = [];
  List<AppointmentItemModel> _userAppointments = [];
  UserDataModel? _userData;
  String _currentSearchQuery = '';
  String _currentCategory = 'Toate';
  String _currentSort = 'rating_desc';

  DoctorCubit({
    required this.repository,
    this.localDataSource,
    AppStorage? storage,
    DateTime Function()? now,
  })  : storage = storage ?? LocalAppStorage(),
        _now = now ?? DateTime.now,
        super(DoctorInitial());

  Future<void> fetchAppData() async {
    emit(DoctorLoading());
    try {
      _appData = await repository.fetchFeedFromApi();
      _allDoctors = _appData!.doctors;
      _userData = _appData!.user;

      // Citire din stocarea locală persistentă
      final savedData = await storage.read();
      if (savedData != null) {
        if (savedData['user'] != null) {
          _userData = UserDataModel.fromJson(savedData['user'] as Map<String, dynamic>);
        }
        if (savedData['favorites'] != null) {
          final favIds = Set<String>.from(savedData['favorites'] as List);
          _allDoctors = _allDoctors.map((doc) {
            return doc.copyWith(isFavorite: favIds.contains(doc.id));
          }).toList();
        }
        if (savedData['appointments'] != null) {
          _userAppointments = (savedData['appointments'] as List)
              .map((a) => AppointmentItemModel.fromJson(a as Map<String, dynamic>))
              .toList();
        }
      }

      _applyFilterAndSort();
    } catch (e) {
      emit(DoctorError('A apărut o eroare la încărcarea datelor: $e'));
    }
  }

  Future<void> refreshAppData() async {
    await fetchAppData();
  }

  void searchDoctors(String query) {
    _currentSearchQuery = query;
    _applyFilterAndSort();
  }

  void filterByCategory(String category) {
    _currentCategory = category;
    _applyFilterAndSort();
  }

  void sortDoctors(String sortOption) {
    _currentSort = sortOption;
    _applyFilterAndSort();
  }

  void resetFilters() {
    _currentSearchQuery = '';
    _currentCategory = 'Toate';
    _currentSort = 'rating_desc';
    _applyFilterAndSort();
  }

  Future<void> toggleFavorite(String doctorId) async {
    _allDoctors = _allDoctors.map((doc) {
      if (doc.id == doctorId) {
        return doc.copyWith(isFavorite: !doc.isFavorite);
      }
      return doc;
    }).toList();

    await _persist();
    _applyFilterAndSort();
  }

  Future<void> updateProfile(String name) async {
    if (_userData == null) return;
    _userData = UserDataModel(
      name: name,
      greeting: 'Hi, $name',
      subtitle: _userData!.subtitle,
      avatarUrl: _userData!.avatarUrl,
    );

    await _persist();
    _applyFilterAndSort();
  }

  /// Adaugă o programare nouă cu orice dată și oră alesă de utilizator
  Future<void> addAppointment({
    required DoctorModel doctor,
    required DateTime dateTime,
    String notes = '',
  }) async {
    final now = _now();
    if (!dateTime.isAfter(now)) {
      throw ArgumentError('Alege o dată și o oră din viitor.');
    }

    // Verifică dacă există deja o programare la aceeași oră cu același doctor
    final conflict = _userAppointments.any(
      (a) => a.doctorId == doctor.id && a.status != 'Cancelled' && a.dateTime == dateTime,
    );
    if (conflict) {
      throw ArgumentError('Ai deja o programare cu acest medic la această oră.');
    }

    final newAppointment = AppointmentItemModel(
      id: 'app-${DateTime.now().millisecondsSinceEpoch}',
      doctorId: doctor.id,
      doctorName: doctor.name,
      doctorSpecialty: doctor.specialty,
      doctorAvatarUrl: doctor.avatarUrl,
      date: appointmentDate(dateTime),
      time: appointmentTime(dateTime),
      dateTime: dateTime,
      status: 'Upcoming',
      priceFormatted: doctor.formattedPrice,
      notes: notes,
    );

    final previousAppointments = List<AppointmentItemModel>.from(_userAppointments);
    _userAppointments = [newAppointment, ..._userAppointments];

    try {
      await _persist();
      _applyFilterAndSort();
    } catch (e) {
      _userAppointments = previousAppointments;
      _applyFilterAndSort();
      rethrow;
    }
  }

  /// Actualizează data și ora unei programări existente
  Future<void> updateAppointmentDateTime({
    required String appointmentId,
    required DateTime newDateTime,
    String? notes,
  }) async {
    final now = _now();
    final target = _userAppointments.firstWhere((a) => a.id == appointmentId);
    if (target.status == 'Cancelled') {
      throw ArgumentError('Nu poți modifica o programare anulată.');
    }
    if (!newDateTime.isAfter(now)) {
      throw ArgumentError('Alege o dată și o oră din viitor.');
    }

    final conflict = _userAppointments.any(
      (a) => a.id != appointmentId && a.doctorId == target.doctorId && a.status != 'Cancelled' && a.dateTime == newDateTime,
    );
    if (conflict) {
      throw ArgumentError('Ai deja o programare cu acest medic la această oră.');
    }

    _userAppointments = _userAppointments.map((app) {
      if (app.id == appointmentId) {
        return app.copyWith(
          dateTime: newDateTime,
          date: appointmentDate(newDateTime),
          time: appointmentTime(newDateTime),
          notes: notes ?? app.notes,
        );
      }
      return app;
    }).toList();

    await _persist();
    _applyFilterAndSort();
  }

  /// Anulează/șterge o programare
  Future<void> cancelAppointment(String appointmentId) async {
    _userAppointments = _userAppointments.map((app) {
      if (app.id == appointmentId) {
        return app.copyWith(status: 'Cancelled');
      }
      return app;
    }).toList();

    await _persist();
    _applyFilterAndSort();
  }

  Future<void> _persist() async {
    final favIds = _allDoctors.where((d) => d.isFavorite).map((d) => d.id).toList();
    final appointmentsJson = _userAppointments.map((a) => a.toJson()).toList();

    await storage.write({
      if (_userData != null) 'user': _userData!.toJson(),
      'favorites': favIds,
      'appointments': appointmentsJson,
    });
  }

  void _applyFilterAndSort() {
    if (_appData == null) return;

    List<DoctorModel> list = List.from(_allDoctors);

    // 1. Căutare
    if (_currentSearchQuery.isNotEmpty) {
      final q = _currentSearchQuery.toLowerCase();
      list = list.where((d) {
        return d.name.toLowerCase().contains(q) ||
            d.specialty.toLowerCase().contains(q) ||
            d.location.toLowerCase().contains(q);
      }).toList();
    }

    // 2. Filtrare Categorie / Specialitate
    if (_currentCategory != 'Toate') {
      list = list.where((d) => d.specialty == _currentCategory).toList();
    }

    // 3. Sortare
    switch (_currentSort) {
      case 'name_asc':
        list.sort((a, b) => a.name.compareTo(b.name));
        break;
      case 'name_desc':
        list.sort((a, b) => b.name.compareTo(a.name));
        break;
      case 'rating_asc':
        list.sort((a, b) => a.rating.compareTo(b.rating));
        break;
      case 'rating_desc':
        list.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'price_asc':
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'price_desc':
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
    }

    emit(DoctorSuccess(
      user: _userData ?? _appData!.user,
      appointment: _appData!.appointment,
      healthServices: _appData!.healthServices,
      allDoctors: _allDoctors,
      filteredDoctors: list,
      userAppointments: _userAppointments,
      appointmentDetails: _appData!.appointmentDetails,
      searchQuery: _currentSearchQuery,
      selectedCategory: _currentCategory,
      selectedSort: _currentSort,
    ));
  }
}
