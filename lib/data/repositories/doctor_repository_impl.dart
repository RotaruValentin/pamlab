import '../../domain/repositories/doctor_repository.dart';
import '../datasources/doctor_remote_datasource.dart';
import '../models/app_data_model.dart';

class DoctorRepositoryImpl implements DoctorRepository {
  final DoctorRemoteDataSource remoteDataSource;

  DoctorRepositoryImpl({required this.remoteDataSource});

  @override
  Future<AppDataResponse> fetchFeedFromApi() async {
    return await remoteDataSource.fetchFeed();
  }

  @override
  Future<AppointmentDetailsConfigModel> fetchDetailsFromApi() async {
    return await remoteDataSource.fetchDetails();
  }
}
