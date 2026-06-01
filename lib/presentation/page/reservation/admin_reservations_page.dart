import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:nailuxe/data/models/reservation_model.dart';
import 'package:nailuxe/data/services/auth_service.dart';
import 'package:nailuxe/data/services/reservation_service.dart';
import 'package:url_launcher/url_launcher.dart';

class AdminReservationsPage extends StatefulWidget {
  const AdminReservationsPage({super.key});

  @override
  State<AdminReservationsPage> createState() => _AdminReservationsPageState();
}

class _AdminReservationsPageState extends State<AdminReservationsPage> {
  final ReservationService _reservationService = ReservationService();
  final AuthService _authService = AuthService();

  List<ReservationModel> reservations = [];
  bool loading = true;

  String selectedStatus = 'PENDING';

  final List<Map<String, String>> statusFilters = [
    {'key': 'PENDING', 'label': 'Pendientes'},
    {'key': 'CONFIRMED', 'label': 'Aceptadas'},
    {'key': 'COMPLETED', 'label': 'Completadas'},
    {'key': 'CANCELLED', 'label': 'Canceladas'},
    {'key': 'REJECTED', 'label': 'Rechazadas'},
  ];

  // Paleta de colores Luxury e Identidad de Nailuxe
  final Color brandPink = const Color(0xFFFF4B72);
  final Color brandPurple = const Color(0xFFB983FF);
  final Color brandMagenta = const Color(0xFFFF2A6D);
  final Color backgroundColor = const Color(0xFFF9F6FF);
  final Color darkText = const Color(0xFF1A1A1A);
  final Color mutedText = const Color(0xFF666666);

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  Future<void> loadReservations() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await _reservationService.getReservationsByStatus(
        selectedStatus,
      );

      setState(() {
        reservations = response;
      });
    } catch (e) {
      showError(e.toString());
    }

    setState(() {
      loading = false;
    });
  }

  Future<void> approveReservation(ReservationModel reservation) async {
    try {
      final adminId = await _authService.getUserId();
      if (adminId == null) throw Exception("Administrador no autenticado");

      await _reservationService.approveReservation(reservation.id!, adminId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          content: Text(
            "Reserva aprobada con éxito",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
      loadReservations();
    } catch (e) {
      showError(e.toString());
    }
  }

  Future<void> rejectReservation(ReservationModel reservation) async {
    final reasonController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            "Rechazar Reserva",
            style: TextStyle(color: darkText, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: reasonController,
            maxLines: 3,
            style: TextStyle(color: darkText, fontSize: 14),
            decoration: InputDecoration(
              hintText: "Ingrese el motivo del rechazo...",
              hintStyle: TextStyle(color: mutedText.withOpacity(0.6)),
              filled: true,
              fillColor: backgroundColor,
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color(0xFFFFE5EC)),
                borderRadius: BorderRadius.circular(14),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: brandPink),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                "Cancelar",
                style: TextStyle(color: mutedText, fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: brandPink,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              onPressed: () {
                if (reasonController.text.trim().isEmpty) return;
                Navigator.pop(context, true);
              },
              child: const Text(
                "Rechazar",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (result != true) return;

    try {
      final adminId = await _authService.getUserId();
      if (adminId == null) throw Exception("Administrador no autenticado");

      await _reservationService.rejectReservation(
        reservation.id!,
        adminId,
        reasonController.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: brandPink,
          behavior: SnackBarBehavior.floating,
          content: const Text(
            "Reserva rechazada",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
      loadReservations();
    } catch (e) {
      showError(e.toString());
    }
  }

  Future<void> cancelReservation(ReservationModel reservation) async {
    final reasonController = TextEditingController();
    final result = await showDialog<bool>(
      context: context,
      builder: (_) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            "Cancelar Reserva",
            style: TextStyle(color: darkText, fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: reasonController,
            maxLines: 3,
            style: TextStyle(color: darkText, fontSize: 14),
            decoration: InputDecoration(
              hintText: "Ingrese el motivo de la cancelación...",
              hintStyle: TextStyle(color: mutedText.withOpacity(0.6)),
              filled: true,
              fillColor: backgroundColor,
              enabledBorder: OutlineInputBorder(
                borderSide: const BorderSide(color: Color(0xFFFFE5EC)),
                borderRadius: BorderRadius.circular(14),
              ),
              focusedBorder: OutlineInputBorder(
                borderSide: BorderSide(color: brandPurple),
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                "Volver",
                style: TextStyle(color: mutedText, fontWeight: FontWeight.bold),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
              ),
              onPressed: () {
                if (reasonController.text.trim().isEmpty) return;
                Navigator.pop(context, true);
              },
              child: const Text(
                "Cancelar Reserva",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );

    if (result != true) return;

    try {
      final adminId = await _authService.getUserId();
      if (adminId == null) throw Exception("Administrador no autenticado");

      await _reservationService.cancelReservation(
        reservation.id!,
        adminId,
        reasonController.text.trim(),
      );

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.orange,
          behavior: SnackBarBehavior.floating,
          content: Text(
            "Reserva cancelada correctamente",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
      loadReservations();
    } catch (e) {
      showError(e.toString());
    }
  }

  Future<void> completeReservation(ReservationModel reservation) async {
    try {
      final adminId = await _authService.getUserId();
      if (adminId == null) throw Exception("Administrador no autenticado");

      await _reservationService.completeReservation(reservation.id!, adminId);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.blue,
          behavior: SnackBarBehavior.floating,
          content: Text(
            "Reserva completada correctamente",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
      loadReservations();
    } catch (e) {
      showError(e.toString());
    }
  }

  Future<void> openClientMap(ReservationModel reservation) async {
    final location = reservation.location;
    if (location == null) {
      showError("No existe ubicación registrada");
      return;
    }

    final Uri url = Uri.parse(
      "http://maps.google.com/?q=${location.latitude},${location.longitude}",
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      showError("No se pudo abrir Google Maps");
    }
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: brandPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  String formatDate(String date) {
    try {
      final parsed = DateTime.parse(date);
      return DateFormat('dd/MM/yyyy').format(parsed);
    } catch (_) {
      return date;
    }
  }

  Widget buildReservationCard(ReservationModel reservation) {
    // Traducción lógica de modalidad solicitada
    final String serviceModeEs = reservation.serviceMode == "AT_HOME_ADMIN"
        ? "Domicilio del Admin"
        : "Domicilio del Cliente";

    return Container(
      margin: const EdgeInsets.only(bottom: 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFFFE5EC), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: darkText.withOpacity(0.02),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [brandPink, brandPurple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: brandPink.withOpacity(0.2),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Center(
                    child: Text(
                      reservation.client?.fullName
                              .substring(0, 1)
                              .toUpperCase() ??
                          "?",
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reservation.client?.fullName ?? "Cliente sin nombre",
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: darkText,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        reservation.client?.phone ?? "Sin teléfono",
                        style: TextStyle(
                          color: mutedText,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                // Se removió por completo el badge del estado a petición del usuario.
              ],
            ),
            const SizedBox(height: 16),
            Divider(color: backgroundColor, height: 1, thickness: 1.2),
            const SizedBox(height: 16),
            infoRow(
              Icons.design_services_outlined,
              "Servicio",
              reservation.servi?.name ?? "-",
            ),
            infoRow(
              Icons.calendar_month_outlined,
              "Fecha",
              formatDate(reservation.reservationDate),
            ),
            infoRow(
              Icons.access_time_outlined,
              "Horario",
              "${reservation.startTime} - ${reservation.endTime}",
            ),
            infoRow(
              Icons.home_repair_service_outlined,
              "Modalidad",
              serviceModeEs,
            ),
            infoRow(
              Icons.attach_money_outlined,
              "Precio Final",
              "S/ ${reservation.finalPrice.toStringAsFixed(2)}",
            ),

            if (reservation.rejectionReason != null &&
                reservation.rejectionReason!.isNotEmpty)
              infoRow(
                Icons.error_outline_rounded,
                "Motivo Rechazo",
                reservation.rejectionReason!,
                isError: true,
              ),

            if (reservation.cancellationReason != null &&
                reservation.cancellationReason!.isNotEmpty)
              infoRow(
                Icons.error_outline_rounded,
                "Motivo Cancelación",
                reservation.cancellationReason!,
                isError: true,
              ),

            if ((reservation.serviceMode == "AT_HOME_CLIENT" ||
                    reservation.serviceMode == "AT_HOME_ADMIN") &&
                reservation.location != null) ...[
              const SizedBox(height: 12),
              Text(
                reservation.serviceMode == "AT_HOME_ADMIN"
                    ? "Ubicación del Administrador"
                    : "Ubicación del Cliente",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: darkText,
                ),
              ),
              const SizedBox(height: 10),
              GestureDetector(
                onTap: () => openClientMap(reservation),
                child: Container(
                  width: double.infinity,
                  height: 150,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    image: DecorationImage(
                      image: NetworkImage(
                        "https://maps.googleapis.com/maps/api/staticmap?"
                        "center=${reservation.location!.latitude},${reservation.location!.longitude}"
                        "&zoom=16&size=600x400"
                        "&markers=color:red%7C${reservation.location!.latitude},${reservation.location!.longitude}",
                      ),
                      fit: BoxFit.cover,
                    ),
                  ),
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                      color: Colors.black.withOpacity(0.25),
                    ),
                    child: const Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.location_on_rounded,
                            color: Color(0xFFFF2A6D),
                            size: 36,
                          ),
                          SizedBox(height: 6),
                          Text(
                            "Abrir en Google Maps",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                reservation.location?.address ?? "",
                style: TextStyle(
                  color: mutedText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],

            if (reservation.status == 'PENDING' ||
                reservation.status == 'CONFIRMED') ...[
              const SizedBox(height: 18),
              Row(
                children: [
                  if (reservation.status == 'PENDING') ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => approveReservation(reservation),
                        icon: const Icon(Icons.check_rounded, size: 18),
                        label: const Text(
                          "Aprobar",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green.shade600,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          minimumSize: const Size.fromHeight(46),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => rejectReservation(reservation),
                        icon: const Icon(Icons.close_rounded, size: 18),
                        label: const Text(
                          "Rechazar",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFFFFF0F2),
                          foregroundColor: brandPink,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          minimumSize: const Size.fromHeight(46),
                        ),
                      ),
                    ),
                  ],
                  if (reservation.status == 'CONFIRMED') ...[
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => completeReservation(reservation),
                        icon: const Icon(Icons.done_all_rounded, size: 18),
                        label: const Text(
                          "Completar",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: brandPurple,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          minimumSize: const Size.fromHeight(46),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: () => cancelReservation(reservation),
                        icon: const Icon(Icons.cancel_outlined, size: 18),
                        label: const Text(
                          "Cancelar",
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.orange.withOpacity(0.12),
                          foregroundColor: Colors.orange.shade800,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          minimumSize: const Size.fromHeight(46),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget infoRow(
    IconData icon,
    String label,
    String value, {
    bool isError = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: isError ? brandPink : brandPurple),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: TextStyle(
                  color: isError ? brandPink : darkText,
                  fontSize: 14,
                ),
                children: [
                  TextSpan(
                    text: "$label: ",
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: mutedText,
                    ),
                  ),
                  TextSpan(
                    text: value,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: isError ? brandPink : darkText,
                      fontStyle: isError ? FontStyle.italic : FontStyle.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: darkText, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Panel de Reservas",
          style: TextStyle(
            color: darkText,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: false,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Container(
            height: 60,
            color: Colors.white,
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: statusFilters.length,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              physics: const BouncingScrollPhysics(),
              itemBuilder: (context, index) {
                final filter = statusFilters[index];
                final isSelected = selectedStatus == filter['key'];
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4.0),
                  child: InkWell(
                    onTap: () {
                      setState(() {
                        selectedStatus = filter['key']!;
                      });
                      loadReservations();
                    },
                    borderRadius: BorderRadius.circular(30),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        gradient: isSelected
                            ? LinearGradient(colors: [brandPink, brandPurple])
                            : null,
                        color: isSelected ? null : backgroundColor,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(
                        child: Text(
                          filter['label']!,
                          style: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : darkText.withOpacity(0.8),
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.w600,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      ),
      body: loading
          ? Center(
              child: SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(brandMagenta),
                ),
              ),
            )
          : reservations.isEmpty
          ? RefreshIndicator(
              onRefresh: loadReservations,
              color: brandMagenta,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: [
                  const SizedBox(height: 180),
                  Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.layers_clear_outlined,
                          size: 48,
                          color: brandPink.withOpacity(0.4),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          "No tienes reservas ${(statusFilters.firstWhere((e) => e['key'] == selectedStatus)['label'] ?? '').toLowerCase()}",
                          style: TextStyle(
                            fontSize: 14,
                            color: mutedText,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            )
          : RefreshIndicator(
              onRefresh: loadReservations,
              color: brandMagenta,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 18,
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: reservations.length,
                itemBuilder: (_, index) {
                  final reservation = reservations[index];
                  return buildReservationCard(reservation);
                },
              ),
            ),
    );
  }
}
