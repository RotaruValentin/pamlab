import '../datasources/doctor_local_datasource.dart';
import '../models/app_data_model.dart';

class DoctorRepository {
  final DoctorLocalDataSource localDataSource;

  DoctorRepository({required this.localDataSource});

  Future<AppDataResponse> getAppData() async {
    return await localDataSource.loadAppData();
  }
}
