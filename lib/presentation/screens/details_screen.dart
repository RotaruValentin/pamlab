import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/app_data_model.dart';
import '../../data/models/doctor_model.dart';
import '../../logic/cubits/doctor_cubit.dart';
import '../../logic/cubits/doctor_state.dart';
import '../widgets/app_ui.dart';

class DetailsScreen extends StatefulWidget {
  final DoctorModel doctor;

  const DetailsScreen({super.key, required this.doctor});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  String _selectedTimeSlot = '11.00 AM';
  String _selectedDateSlot = 'Sun 4';

  void _bookAppointment(BuildContext context, DoctorModel doctor) {
    openBooking(context, doctor: doctor);
  }

  void _showActionDialog(String type) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text('Sesiune $type cu ${widget.doctor.name}'),
        content: const Text('Conexiunea a fost inițiată cu succes prin REST API!'),
        actions: [
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF129AA6)),
            onPressed: () => Navigator.pop(context),
            child: const Text('Închide', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryTeal = Color(0xFF129AA6);

    return BlocBuilder<DoctorCubit, DoctorState>(
      builder: (context, state) {
        DoctorModel currentDoctor = widget.doctor;
        AppointmentDetailsConfigModel? detailsConfig;

        if (state is DoctorSuccess) {
          currentDoctor = state.allDoctors.firstWhere(
            (d) => d.id == widget.doctor.id,
            orElse: () => widget.doctor,
          );
          detailsConfig = state.appointmentDetails;
        }

        final timeSlots = detailsConfig != null && detailsConfig.workingHoursSlots.isNotEmpty
            ? detailsConfig.workingHoursSlots.map((s) => s.label).toList()
            : ['10.00 AM', '11.00 AM', '12.00 PM'];

        final dateSlots = detailsConfig != null && detailsConfig.dateSlots.isNotEmpty
            ? detailsConfig.dateSlots.map((s) => s.label).toList()
            : ['Sun 4', 'Mon 5', 'Tue 6'];

        return Scaffold(
          backgroundColor: Colors.white,
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(
                Icons.chevron_left_rounded,
                color: Color(0xFF1E293B),
                size: 28,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            centerTitle: true,
            title: Text(
              detailsConfig?.title ?? 'Appointment',
              style: const TextStyle(
                color: primaryTeal,
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Programare nouă',
                icon: const Icon(Icons.add_circle_outline, color: primaryTeal),
                onPressed: () => openBooking(context, doctor: currentDoctor),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Doctor Info Card Container
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Doctor Photo Hero
                              Hero(
                                tag: 'doctor_avatar_${currentDoctor.id}',
                                child: ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.asset(
                                    currentDoctor.avatarUrl,
                                    width: 80,
                                    height: 80,
                                    fit: BoxFit.cover,
                                    alignment: currentDoctor.id == 'doctor-002'
                                        ? Alignment.center
                                        : const Alignment(0, -0.2),
                                    errorBuilder: (ctx, err, stack) => Image.network(
                                      currentDoctor.avatarUrl,
                                      width: 80,
                                      height: 80,
                                      fit: BoxFit.cover,
                                      errorBuilder: (c, e, s) => Container(
                                        width: 80,
                                        height: 80,
                                        color: const Color(0xFFE2E8F0),
                                        child: const Icon(Icons.person, size: 32, color: Colors.white),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Doctor Name + Action Buttons
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        Flexible(
                                          child: Text(
                                            currentDoctor.name,
                                            style: const TextStyle(
                                              fontSize: 13.5,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF1E293B),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            if (detailsConfig?.messageAction ?? true)
                                              _buildCircularActionButton(
                                                icon: Icons.chat_bubble_outline_rounded,
                                                onTap: () => _showActionDialog('Chat'),
                                              ),
                                            const SizedBox(width: 2),
                                            if (detailsConfig?.callAction ?? true)
                                              _buildCircularActionButton(
                                                icon: Icons.phone_outlined,
                                                onTap: () => _showActionDialog('Apel'),
                                              ),
                                            const SizedBox(width: 2),
                                            if (detailsConfig?.videoCallAction ?? true)
                                              _buildCircularActionButton(
                                                icon: Icons.videocam_outlined,
                                                onTap: () => _showActionDialog('Video Call'),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      detailsConfig?.clinic ?? currentDoctor.specialty,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: primaryTeal.withAlpha((0.8 * 255).round()),
                                        fontWeight: FontWeight.w500,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 8),

                                    // Payment Row
                                    Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Payment',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF1E293B),
                                          ),
                                        ),
                                        Text(
                                          detailsConfig?.paymentFormatted ?? currentDoctor.formattedPrice,
                                          style: const TextStyle(
                                            fontSize: 13.5,
                                            fontWeight: FontWeight.bold,
                                            color: primaryTeal,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Details Section
                        const Text(
                          'Details',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          detailsConfig?.detailsDescription ?? currentDoctor.bio,
                          style: const TextStyle(
                            fontSize: 11.5,
                            height: 1.4,
                            color: Color(0xFF94A3B8),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Working Hours Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Working Hours',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'See All',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: primaryTeal,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: timeSlots.map((slot) {
                              final isSelected = slot == _selectedTimeSlot;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedTimeSlot = slot;
                                  });
                                },
                                child: Container(
                                  width: 90,
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? primaryTeal
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      slot,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 14),

                        // Date Section
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Date',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1E293B),
                              ),
                            ),
                            TextButton(
                              onPressed: () {},
                              style: TextButton.styleFrom(
                                padding: EdgeInsets.zero,
                                minimumSize: Size.zero,
                                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              ),
                              child: const Text(
                                'See All',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w500,
                                  color: primaryTeal,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: dateSlots.map((slot) {
                              final isSelected = slot == _selectedDateSlot;
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _selectedDateSlot = slot;
                                  });
                                },
                                child: Container(
                                  width: 90,
                                  margin: const EdgeInsets.only(right: 8),
                                  padding: const EdgeInsets.symmetric(vertical: 10),
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? primaryTeal
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Center(
                                    child: Text(
                                      slot,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: isSelected
                                            ? Colors.white
                                            : const Color(0xFF1E293B),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 14),
                      ],
                    ),
                  ),
                ),

                // Bottom Book an Appointment Button
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                  child: SizedBox(
                    width: double.infinity,
                    height: 46,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: primaryTeal,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: () => _bookAppointment(context, currentDoctor),
                      child: Text(
                        detailsConfig?.bookAppointmentLabel ?? 'Book an Appointment',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCircularActionButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 22,
        height: 22,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFF1F5F9),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Icon(
          icon,
          size: 11,
          color: const Color(0xFF64748B),
        ),
      ),
    );
  }
}
