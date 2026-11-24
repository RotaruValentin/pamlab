import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../logic/cubits/doctor_cubit.dart';
import '../../logic/cubits/doctor_state.dart';
import '../widgets/app_ui.dart';
import '../widgets/appointment_card.dart';

class AppointmentsScreen extends StatefulWidget {
  final bool embedded;
  const AppointmentsScreen({super.key, this.embedded = false});
  @override
  State<AppointmentsScreen> createState() => _AppointmentsScreenState();
}

class _AppointmentsScreenState extends State<AppointmentsScreen> {
  int _filter = 0;
  @override
  Widget build(BuildContext context) {
    final body = BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, state) {
        if (state is! DoctorSuccess) {
          return const Center(child: CircularProgressIndicator());
        }
        final now = DateTime.now();
        final list = state.userAppointments
            .where(
              (a) => _filter == 0
                  ? a.status != 'Cancelled' && a.dateTime.isAfter(now)
                  : _filter == 1
                  ? a.status != 'Cancelled' && !a.dateTime.isAfter(now)
                  : a.status == 'Cancelled',
            )
            .toList();
        if (_filter != 0) list.sort((a, b) => b.dateTime.compareTo(a.dateTime));
        return ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SectionTitle('Agenda ta'),
            const Text('Toate consultațiile, într-un singur loc.'),
            const SizedBox(height: 20),
            SegmentedButton<int>(
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 12,
                ),
              ),
              segments: const [
                ButtonSegment(value: 0, label: Text('Viitoare')),
                ButtonSegment(value: 1, label: Text('Trecute')),
                ButtonSegment(value: 2, label: Text('Anulate')),
              ],
              selected: {_filter},
              onSelectionChanged: (value) =>
                  setState(() => _filter = value.first),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: () => openBooking(context),
              icon: const Icon(Icons.add),
              label: const Text('Programare nouă'),
            ),
            const SizedBox(height: 16),
            if (list.isEmpty)
              const BlankSlate(
                icon: Icons.event_available_outlined,
                title: 'Agenda este liberă',
                message: 'Nu ai programări în această categorie. Alege un medic și un moment potrivit.',
              )
            else
              ...list.map((a) => AppointmentCard(appointment: a)),
          ],
        );
      },
    );
    return widget.embedded
        ? body
        : AppPage(title: 'Programările mele', body: body);
  }
}
