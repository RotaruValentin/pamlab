import '../../data/models/app_data_model.dart';

abstract class DoctorRepository {
  Future<AppDataResponse> fetchFeedFromApi();
  Future<AppointmentDetailsConfigModel> fetchDetailsFromApi();
}
