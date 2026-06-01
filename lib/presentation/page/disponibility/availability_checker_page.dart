import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nailuxe/data/services/availability_service.dart';
import 'package:nailuxe/routing/app_router.dart';

class AvailabilityCheckerPage extends StatefulWidget {
  const AvailabilityCheckerPage({super.key});

  @override
  State<AvailabilityCheckerPage> createState() =>
      _AvailabilityCheckerPageState();
}

class _AvailabilityCheckerPageState extends State<AvailabilityCheckerPage> {
  final AvailabilityService _availabilityService = AvailabilityService();

  DateTime selectedDate = DateTime.now();
  bool isLoading = false;

  List<String> availableSlots = [];
  List<String> occupiedSlots = [];

  Future<void> loadAvailability() async {
    setState(() {
      isLoading = true;
    });

    try {
      final formattedDate = DateFormat('yyyy-MM-dd').format(selectedDate);
      final response = await _availabilityService.getAvailability(
        date: formattedDate,
      );

      setState(() {
        availableSlots = List<String>.from(response["availableSlots"] ?? []);
        occupiedSlots = List<String>.from(response["occupiedSlots"] ?? []);
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFFF4B72),
          content: Text(
            e.toString(),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    setState(() {
      isLoading = false;
    });
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 730)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFF4B72),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF1A1A1A),
            ), dialogTheme: DialogThemeData(backgroundColor: Colors.white),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });
      await loadAvailability();
    }
  }

  @override
  void initState() {
    super.initState();
    loadAvailability();
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat('dd/MM/yyyy').format(selectedDate);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F6FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 10),
          child: IconButton(
            icon: const Icon(
              Icons.arrow_back_ios_new,
              color: Color(0xFF1A1A1A),
              size: 20,
            ),
            onPressed: () => Navigator.pop(context),
          ),
        ),
        title: const Text(
          "Disponibilidad",
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // CARD CONSULTA DE FECHA (Gradiente base de la app)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(24),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF4B72), Color(0xFFB983FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF4B72).withOpacity(0.2),
                            blurRadius: 20,
                            spreadRadius: 1,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Consultar horarios",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Visualiza horarios libres y ocupados según reservas, excepciones y horarios configurados.",
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.9),
                              fontSize: 13,
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 22),
                          InkWell(
                            onTap: pickDate,
                            borderRadius: BorderRadius.circular(16),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.calendar_month,
                                    color: Color(0xFFFF4B72),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Text(
                                      formattedDate,
                                      style: const TextStyle(
                                        color: Color(0xFF1A1A1A),
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const Icon(
                                    Icons.edit_calendar,
                                    color: Color(0xFF666666),
                                    size: 20,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // LISTADO DE BLOQUES DE HORARIOS
                    if (isLoading)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(40),
                          child: SizedBox(
                            width: 30,
                            height: 30,
                            child: CircularProgressIndicator(
                              strokeWidth: 3,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFFFF2A6D),
                              ),
                            ),
                          ),
                        ),
                      ),

                    if (!isLoading) ...[
                      // SECCIÓN DISPONIBLES
                      _buildSectionTitle("Horarios Disponibles"),
                      const SizedBox(height: 14),
                      availableSlots.isEmpty
                          ? _emptyCard(
                              "No hay horarios disponibles",
                              Icons.event_busy,
                            )
                          : Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: availableSlots.map((slot) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.white,
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(
                                        0xFFB983FF,
                                      ).withOpacity(0.3),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: const Color(
                                          0xFFB983FF,
                                        ).withOpacity(0.06),
                                        blurRadius: 10,
                                        offset: const Offset(0, 4),
                                      ),
                                    ],
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.check_circle,
                                        color: Color(0xFFB983FF),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        slot,
                                        style: const TextStyle(
                                          color: Color(0xFF1A1A1A),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                      const SizedBox(height: 30),

                      // SECCIÓN OCUPADOS
                      _buildSectionTitle("Horarios Ocupados"),
                      const SizedBox(height: 14),
                      occupiedSlots.isEmpty
                          ? _emptyCard(
                              "No existen reservas ocupadas",
                              Icons.check_circle_outline,
                            )
                          : Wrap(
                              spacing: 10,
                              runSpacing: 10,
                              children: occupiedSlots.map((slot) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(
                                      0xFF666666,
                                    ).withOpacity(0.05),
                                    borderRadius: BorderRadius.circular(14),
                                    border: Border.all(
                                      color: const Color(
                                        0xFF666666,
                                      ).withOpacity(0.15),
                                      width: 1,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(
                                        Icons.cancel,
                                        color: Color(0xFF888888),
                                        size: 16,
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        slot,
                                        style: const TextStyle(
                                          color: Color(0xFF666666),
                                          fontSize: 14,
                                          fontWeight: FontWeight.w500,
                                          decoration:
                                              TextDecoration.lineThrough,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                            ),
                      const SizedBox(height: 35),

                      // BOTÓN ACCIÓN PRINCIPAL (Vibrante Magenta / CTA)
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Navigator.pushNamed(
                              context,
                              AppRouter.createReservation,
                            );
                          },
                          style:
                              ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFFFF2A6D),
                                foregroundColor: Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                shadowColor: const Color(
                                  0xFFFF2A6D,
                                ).withOpacity(0.4),
                              ).copyWith(
                                elevation:
                                    WidgetStateProperty.resolveWith<double>(
                                      (Set<WidgetState> states) =>
                                          states.contains(WidgetState.pressed)
                                          ? 2
                                          : 6,
                                    ),
                              ),
                          icon: const Icon(
                            Icons.calendar_month,
                            color: Colors.white,
                            size: 20,
                          ),
                          label: const Text(
                            "Crear Reserva",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              letterSpacing: 0.5,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF1A1A1A),
        fontSize: 16,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.3,
      ),
    );
  }

  Widget _emptyCard(String text, IconData icon) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF666666).withOpacity(0.1)),
      ),
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF888888), size: 38),
          const SizedBox(height: 10),
          Text(
            text,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFF666666),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
