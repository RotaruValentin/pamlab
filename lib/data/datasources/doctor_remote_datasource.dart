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
    final json = await apiClient.getJson(AppConstants.feedUrl);

    return AppDataResponse(
      user: UserDataModel.fromJson(json['user'] as Map<String, dynamic>),
      appointment: AppointmentInfoModel.fromJson(
        json['appointment'] as Map<String, dynamic>,
      ),
      healthServices: (json['healthServices'] as List)
          .cast<Map<String, dynamic>>()
          .map(HealthServiceModel.fromJson)
          .toList(),
      doctors: (json['nearbyDoctors'] as List)
          .cast<Map<String, dynamic>>()
          .map(DoctorModel.fromJson)
          .toList(),
      searchHint: (json['search'] as Map<String, dynamic>?)?['hint'] as String?,
    );
  }

  @override
  Future<AppointmentDetailsConfigModel> fetchDetails() async {
    final json = await apiClient.getJson(AppConstants.detailsUrl);
    return AppointmentDetailsConfigModel.fromJson(json);
  }
}
