import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/appointment_format.dart';
import '../../data/models/appointment_item_model.dart';
import '../../logic/cubits/doctor_cubit.dart';
import '../../logic/cubits/doctor_state.dart';
import '../screens/details_screen.dart';
import 'app_ui.dart';

class AppointmentCard extends StatelessWidget {
  final AppointmentItemModel appointment;
  const AppointmentCard({super.key, required this.appointment});
  Future<void> _cancel(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Anulezi programarea?'),
        content: Text(
          '${appointment.doctorName}\n${appointmentDate(appointment.dateTime)}, ${appointmentTime(appointment.dateTime)}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Păstrează'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Anulează programarea'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await perform(
        context,
        () => context.read<DoctorCubit>().cancelAppointment(appointment.id),
        success: 'Programare anulată. O găsești în istoric.',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cancelled = appointment.status == 'Cancelled';
    final past = !appointment.dateTime.isAfter(DateTime.now());
    final color = cancelled
        ? Theme.of(context).colorScheme.error
        : Theme.of(context).colorScheme.primary;
    final state = context.read<DoctorCubit>().state;
    final doctor = state is DoctorSuccess
        ? state.allDoctors
              .where((d) => d.id == appointment.doctorId)
              .firstOrNull
        : null;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Portrait(appointment.doctorAvatarUrl),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        appointment.doctorName,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        appointment.doctorSpecialty,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                if (doctor != null)
                  IconButton(
                    tooltip: 'Detalii medic',
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => DetailsScreen(doctor: doctor),
                      ),
                    ),
                    icon: const Icon(Icons.chevron_right),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 16,
              runSpacing: 8,
              children: [
                Text('📅 ${appointmentDate(appointment.dateTime)}'),
                Text('◷ ${appointmentTime(appointment.dateTime)}'),
                if (appointment.priceFormatted.isNotEmpty)
                  Text(
                    appointment.priceFormatted,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              cancelled
                  ? 'Anulată'
                  : past
                  ? 'În trecut'
                  : 'În agenda locală',
              style: TextStyle(color: color, fontWeight: FontWeight.w600),
            ),
            if (appointment.notes.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(appointment.notes),
              ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                if (!cancelled)
                  OutlinedButton.icon(
                    onPressed: () =>
                        openBooking(context, appointment: appointment),
                    icon: const Icon(Icons.edit_calendar),
                    label: const Text('Reprogramează'),
                  ),
                if (!cancelled && !past)
                  TextButton(
                    onPressed: () => _cancel(context),
                    style: TextButton.styleFrom(
                      foregroundColor: Theme.of(context).colorScheme.error,
                    ),
                    child: const Text('Anulează'),
                  ),
                if ((cancelled || past) && doctor != null)
                  TextButton(
                    onPressed: () => openBooking(context, doctor: doctor),
                    child: const Text('Rezervă din nou'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
