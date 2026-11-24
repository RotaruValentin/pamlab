import '../../data/models/app_data_model.dart';
import '../repositories/doctor_repository.dart';

class GetAppointmentDetailsUseCase {
  final DoctorRepository repository;

  GetAppointmentDetailsUseCase(this.repository);

  Future<AppointmentDetailsConfigModel> execute() async {
    return await repository.fetchDetailsFromApi();
  }
}
