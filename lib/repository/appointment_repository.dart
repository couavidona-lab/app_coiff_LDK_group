import 'package:app_coif/models/appointment_model.dart';



abstract class AppointmentRepository {
  Future<void> saveAppointment(AppointmentModel appointment);
}