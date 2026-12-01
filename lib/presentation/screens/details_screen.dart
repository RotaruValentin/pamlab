import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/app_data_model.dart';
import '../../data/models/doctor_model.dart';
import '../../logic/cubits/doctor_cubit.dart';
import '../widgets/app_ui.dart';

class DetailsScreen extends StatefulWidget {
  final DoctorModel? doctor;

  const DetailsScreen({super.key, required DoctorModel this.doctor});
  const DetailsScreen.appointment({super.key}) : doctor = null;

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  late Future<AppointmentDetailsConfigModel> _appointmentDetails = context
      .read<DoctorCubit>()
      .fetchAppointmentDetails();

  @override
  Widget build(BuildContext context) {
    if (widget.doctor case final doctor?) {
      return _DetailsPage(title: 'Detalii medic', doctor: doctor);
    }

    return FutureBuilder<AppointmentDetailsConfigModel>(
      future: _appointmentDetails,
      builder: (context, snapshot) {
        if (snapshot.data case final details?) {
          return _DetailsPage(
            title: details.title,
            doctor: DoctorModel(
              id: 'details-${details.doctorName}',
              name: details.doctorName,
              specialty: '',
              location: details.clinic,
              distance: '',
              rating: null,
              price: details.paymentAmount,
              formattedPrice: details.paymentFormatted,
              dateAdded: '',
              avatarUrl: details.avatarUrl,
              bio: details.detailsDescription,
            ),
            details: details,
          );
        }

        return Scaffold(
          appBar: AppBar(title: const Text('Detalii consultație')),
          body: Center(
            child: snapshot.hasError
                ? BlankSlate(
                    icon: Icons.cloud_off,
                    title: 'Nu am putut încărca detaliile',
                    message: 'Verifică dacă ai conexiune la internet.',
                    actionLabel: 'Încearcă din nou',
                    onAction: () {
                      setState(() {
                        _appointmentDetails = context
                            .read<DoctorCubit>()
                            .fetchAppointmentDetails();
                      });
                    },
                  )
                : const CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}

class _DetailsPage extends StatelessWidget {
  final String title;
  final DoctorModel doctor;
  final AppointmentDetailsConfigModel? details;

  const _DetailsPage({required this.title, required this.doctor, this.details});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = details;
    final canBook = config?.bookingEnabled ?? true;
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton.icon(
          onPressed: canBook
              ? () => openBooking(context, doctor: doctor)
              : null,
          icon: const Icon(Icons.calendar_month_outlined),
          label: Text(config?.bookAppointmentLabel ?? 'Programează'),
        ),
      ),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 650),
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Portrait(doctor.avatarUrl, size: 80),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                doctor.name,
                                style: theme.textTheme.titleLarge,
                              ),
                              if (doctor.specialty.isNotEmpty)
                                Text(doctor.specialty),
                              if (doctor.location.isNotEmpty)
                                Text(doctor.location),
                              if (doctor.distance.isNotEmpty)
                                Text(doctor.distance),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (doctor.formattedPrice.isNotEmpty)
                  ListTile(
                    title: Text(config?.paymentLabel ?? 'Cost consultație'),
                    trailing: Text(doctor.formattedPrice),
                  ),
                if (doctor.bio.isNotEmpty) ...[
                  SectionTitle(config?.detailsTitle ?? 'Despre medic'),
                  Text(doctor.bio),
                ],
                if (config != null) ...[
                  _Slots(
                    title: config.workingHoursTitle,
                    slots: config.workingHoursSlots,
                  ),
                  _Slots(title: config.dateTitle, slots: config.dateSlots),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Slots extends StatelessWidget {
  final String title;
  final List<SlotModel> slots;

  const _Slots({required this.title, required this.slots});

  @override
  Widget build(BuildContext context) {
    if (slots.isEmpty) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionTitle(title),
        Wrap(
          spacing: 8,
          children: [
            for (final slot in slots)
              Chip(
                label: Text(slot.label),
                backgroundColor: slot.selected ? colors.primaryContainer : null,
              ),
          ],
        ),
      ],
    );
  }
}
