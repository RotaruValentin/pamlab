import '../../data/models/app_data_model.dart';
import '../repositories/doctor_repository.dart';

class GetFeedUseCase {
  final DoctorRepository repository;

  GetFeedUseCase(this.repository);

  Future<AppDataResponse> execute() async {
    return await repository.fetchFeedFromApi();
  }
}
