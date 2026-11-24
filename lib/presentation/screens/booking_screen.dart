import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/utils/appointment_format.dart';
import '../../data/models/appointment_item_model.dart';
import '../../data/models/doctor_model.dart';
import '../../logic/cubits/doctor_cubit.dart';
import '../../logic/cubits/doctor_state.dart';
import '../widgets/app_ui.dart';

class BookingScreen extends StatefulWidget {
  final DoctorModel? doctor;
  final AppointmentItemModel? appointment;
  const BookingScreen({super.key, this.doctor, this.appointment});
  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _notes;
  late String _doctorId;
  late DateTime _date;
  late TimeOfDay _time;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final state = context.read<DoctorCubit>().state as DoctorSuccess;
    _doctorId =
        widget.appointment?.doctorId ??
        widget.doctor?.id ??
        state.allDoctors.first.id;
    final suggested =
        widget.appointment?.dateTime ??
        DateTime.now().add(const Duration(days: 1));
    _date = DateUtils.dateOnly(suggested);
    _time = widget.appointment == null
        ? const TimeOfDay(hour: 9, minute: 0)
        : TimeOfDay.fromDateTime(suggested);
    _notes = TextEditingController(text: widget.appointment?.notes ?? '');
  }

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  DateTime get _dateTime =>
      DateTime(_date.year, _date.month, _date.day, _time.hour, _time.minute);

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final initial = _date.isBefore(today) ? today : _date;
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: today,
      lastDate: DateTime(9999, 12, 31),
      helpText: 'Alege orice zi din viitor',
      cancelText: 'Renunță',
      confirmText: 'Alege',
    );
    if (date != null && mounted) {
      setState(() {
        _date = date;
        _error = null;
      });
    }
  }

  Future<void> _pickTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _time,
      helpText: 'Alege orice oră (00:00–23:59)',
      initialEntryMode: TimePickerEntryMode.input,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time != null && mounted) {
      setState(() {
        _time = time;
        _error = null;
      });
    }
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() {
      _saving = true;
      _error = null;
    });
    final cubit = context.read<DoctorCubit>();
    try {
      if (widget.appointment != null) {
        await cubit.updateAppointmentDateTime(
          appointmentId: widget.appointment!.id,
          newDateTime: _dateTime,
          notes: _notes.text,
        );
      } else {
        final state = cubit.state as DoctorSuccess;
        await cubit.addAppointment(
          doctor: state.allDoctors.firstWhere((d) => d.id == _doctorId),
          dateTime: _dateTime,
          notes: _notes.text,
        );
      }
      if (!mounted) return;
      notify(
        context,
        widget.appointment == null
            ? 'Programare salvată în agenda ta.'
            : 'Programare actualizată.',
      );
      Navigator.pop(context);
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = error is ArgumentError
              ? error.message.toString()
              : 'Nu am putut salva. Încearcă din nou.';
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DoctorCubit>().state;
    if (state is! DoctorSuccess) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final doctor = state.allDoctors.firstWhere((d) => d.id == _doctorId);
    return PopScope(
      canPop: !_saving,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            widget.appointment == null ? 'Programare nouă' : 'Reprogramează',
          ),
        ),
        bottomNavigationBar: SafeArea(
          minimum: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Text(
                    _error!,
                    key: const Key('booking-error'),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              FilledButton.icon(
                key: const Key('save-booking'),
                onPressed: _saving ? null : _save,
                icon: _saving
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.check),
                label: Text(_saving ? 'Se salvează…' : 'Salvează programarea'),
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 650),
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      'Un pas către o stare mai bună',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Alege medicul, ziua și ora care ți se potrivesc.',
                    ),
                    const SizedBox(height: 24),
                    DropdownButtonFormField<String>(
                      initialValue: _doctorId,
                      isExpanded: true,
                      decoration: const InputDecoration(labelText: 'Medicul'),
                      items: state.allDoctors
                          .map(
                            (d) => DropdownMenuItem(
                              value: d.id,
                              child: Text(
                                d.name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: _saving || widget.appointment != null
                          ? null
                          : (value) => setState(() {
                              _doctorId = value!;
                              _error = null;
                            }),
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Portrait(doctor.avatarUrl),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    doctor.specialty,
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleMedium,
                                  ),
                                  Text(doctor.location),
                                  Text(
                                    'Cost consultație: ${doctor.formattedPrice}',
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    OutlinedButton.icon(
                      key: const Key('booking-date'),
                      onPressed: _saving ? null : _pickDate,
                      icon: const Icon(Icons.calendar_month_outlined),
                      label: Text('Data: ${appointmentDate(_date)}'),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      key: const Key('booking-time'),
                      onPressed: _saving ? null : _pickTime,
                      icon: const Icon(Icons.schedule),
                      label: Text('Ora: ${appointmentTime(_dateTime)}'),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Poți alege orice zi viitoare și orice minut, inclusiv în weekend.',
                      style: TextStyle(fontSize: 13),
                    ),
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _notes,
                      enabled: !_saving,
                      minLines: 3,
                      maxLines: 5,
                      maxLength: 1000,
                      decoration: const InputDecoration(
                        labelText: 'Notițe (opțional)',
                        hintText: 'Ce vrei să discuți la consultație?',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Programarea este păstrată local pe acest dispozitiv. Confirmarea clinicii și plata nu sunt efectuate în aplicație.',
                      style: TextStyle(fontSize: 12),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
