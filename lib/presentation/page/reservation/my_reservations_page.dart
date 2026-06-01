import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/data/models/reservation_model.dart';
import 'package:nailuxe/data/services/auth_service.dart';
import 'package:nailuxe/data/services/reservation_service.dart';
import 'package:nailuxe/routing/app_router.dart';
import 'package:url_launcher/url_launcher.dart';

class MyReservationsPage extends StatefulWidget {
  const MyReservationsPage({super.key});

  @override
  State<MyReservationsPage> createState() => _MyReservationsPageState();
}

class _MyReservationsPageState extends State<MyReservationsPage> {
  final ReservationService _reservationService = ReservationService();
  final AuthService _authService = AuthService();
  final String baseUrl = ApiConstants.baseUrl;

  List<ReservationModel> reservations = [];

  bool loading = true;
  bool cancelling = false;

  final double adminLat = -6.529878;
  final double adminLng = -76.344372;
  final String adminAddress = "Las Palmas 22200";

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  Future<void> openAdminMap() async {
    final Uri url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$adminLat,$adminLng",
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      showError("No se pudo abrir Google Maps");
    }
  }

  Future<void> loadReservations() async {
    setState(() {
      loading = true;
    });

    try {
      final userId = await _authService.getUserId();

      if (userId == null) {
        throw Exception("Usuario no autenticado");
      }

      final response = await _reservationService.getByClient(userId);

      response.sort((a, b) {
        final dateA = DateTime.parse(a.reservationDate);
        final dateB = DateTime.parse(b.reservationDate);
        return dateB.compareTo(dateA);
      });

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

  void showReservationDetails(ReservationModel reservation) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.75,
          minChildSize: 0.5,
          maxChildSize: 0.9,
          expand: false,
          builder: (_, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 50,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "Detalle de Reserva",
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      Text(
                        "#${reservation.id}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: Color(0xFFB983FF),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),

                  detailItem(
                    Icons.design_services_outlined,
                    "Servicio",
                    reservation.servi?.name ?? "-",
                  ),
                  detailItem(
                    Icons.calendar_month_outlined,
                    "Fecha",
                    formatDate(reservation.reservationDate),
                  ),
                  detailItem(
                    Icons.access_time_rounded,
                    "Horario",
                    "${reservation.startTime} - ${reservation.endTime}",
                  ),
                  detailItem(
                    Icons.home_work_outlined,
                    "Modalidad",
                    reservation.serviceMode == "AT_HOME_ADMIN"
                        ? "Atención en local"
                        : "Servicio a domicilio",
                  ),

                  if (reservation.serviceMode == "AT_HOME_ADMIN") ...[
                    const SizedBox(height: 10),
                    const Text(
                      "Ubicación del Local",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: openAdminMap,
                      child: Container(
                        width: double.infinity,
                        height: 160,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          image: DecorationImage(
                            image: NetworkImage(
                              "https://maps.googleapis.com/maps/api/staticmap?center=$adminLat,$adminLng&zoom=16&size=600x400&markers=color:red%7C$adminLat,$adminLng",
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            color: Colors.black.withOpacity(0.25),
                          ),
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  color: Color(0xFFFF4B72),
                                  size: 40,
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
                      adminAddress,
                      style: const TextStyle(color: Colors.grey, fontSize: 13),
                    ),
                    const SizedBox(height: 15),
                  ],

                  detailItem(
                    Icons.payments_outlined,
                    "Precio Base",
                    "S/. ${reservation.basePrice.toStringAsFixed(2)}",
                  ),
                  detailItem(
                    Icons.discount_outlined,
                    "Descuento aplicado",
                    "S/. ${reservation.discountAmount.toStringAsFixed(2)}",
                  ),
                  detailItem(
                    Icons.monetization_on_rounded,
                    "Monto Total Final",
                    "S/. ${reservation.finalPrice.toStringAsFixed(2)}",
                    isTotal: true,
                  ),
                  detailItem(
                    Icons.info_outline_rounded,
                    "Estado actual",
                    translateStatus(reservation.status),
                    accentColor: getStatusColor(reservation.status),
                  ),

                  if (reservation.rejectionReason != null &&
                      reservation.rejectionReason!.isNotEmpty)
                    detailItem(
                      Icons.cancel_outlined,
                      "Motivo de rechazo",
                      reservation.rejectionReason!,
                      accentColor: const Color(0xFFFF4B72),
                    ),

                  if (reservation.cancellationReason != null &&
                      reservation.cancellationReason!.isNotEmpty)
                    detailItem(
                      Icons.warning_amber_rounded,
                      "Motivo de cancelación",
                      reservation.cancellationReason!,
                      accentColor: Colors.grey,
                    ),

                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget detailItem(
    IconData icon,
    String title,
    String value, {
    bool isTotal = false,
    Color? accentColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        color: isTotal
            ? const Color(0xFFFFE5EC).withOpacity(0.4)
            : const Color(0xFFF9F6FF),
        border: isTotal ? Border.all(color: const Color(0xFFFFE5EC)) : null,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color:
                accentColor ??
                (isTotal ? const Color(0xFFFF4B72) : const Color(0xFFB983FF)),
            size: 22,
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF1A1A1A).withOpacity(0.5),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: isTotal ? 17 : 14,
                    fontWeight: (isTotal || accentColor != null)
                        ? FontWeight.bold
                        : FontWeight.w600,
                    color:
                        accentColor ??
                        (isTotal
                            ? const Color(0xFFFF2A6D)
                            : const Color(0xFF1A1A1A)),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String formatDate(String date) {
    try {
      return DateFormat("dd/MM/yyyy").format(DateTime.parse(date));
    } catch (_) {
      return date;
    }
  }

  String translateStatus(String status) {
    switch (status) {
      case "PENDING":
        return "Pendiente";
      case "CONFIRMED":
        return "Confirmada";
      case "REJECTED":
        return "Rechazada";
      case "CANCELLED":
        return "Cancelada";
      case "COMPLETED":
        return "Completada";
      default:
        return status;
    }
  }

  Color getStatusColor(String status) {
    switch (status) {
      case "PENDING":
        return Colors.amber.shade700;
      case "CONFIRMED":
        return const Color(0xFFB983FF);
      case "REJECTED":
        return const Color(0xFFFF4B72);
      case "CANCELLED":
        return Colors.grey.shade600;
      case "COMPLETED":
        return Colors.green.shade600;
      default:
        return const Color(0xFF1A1A1A);
    }
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFFF4B72),
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F6FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          "Mis Reservas",
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: loadReservations,
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFFF4B72)),
            tooltip: "Actualizar listado",
          ),
          const SizedBox(width: 10),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushNamed(context, AppRouter.services);
        },
        backgroundColor: const Color(0xFFFF2A6D),
        elevation: 4,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          "Nueva Reserva",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.3,
          ),
        ),
      ),
      body: loading
          ? const Center(
              child: SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF2A6D)),
                ),
              ),
            )
          : reservations.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(30),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: const Color(0xFFFF4B72).withOpacity(0.1),
                      ),
                      child: const Icon(
                        Icons.calendar_month_outlined,
                        size: 65,
                        color: Color(0xFFFF4B72),
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      "No tienes reservas registradas",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A1A),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Reserva tu primer servicio premium ahora",
                      style: TextStyle(
                        color: const Color(0xFF1A1A1A).withOpacity(0.5),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRouter.services);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFB983FF),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                        elevation: 0,
                      ),
                      icon: const Icon(
                        Icons.design_services_outlined,
                        size: 20,
                      ),
                      label: const Text(
                        "Ver Servicios",
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : RefreshIndicator(
              color: const Color(0xFFFF2A6D),
              backgroundColor: Colors.white,
              onRefresh: loadReservations,
              child: ListView.builder(
                padding: const EdgeInsets.only(
                  left: 20,
                  right: 20,
                  top: 10,
                  bottom: 90,
                ),
                itemCount: reservations.length,
                physics: const BouncingScrollPhysics(),
                itemBuilder: (_, index) {
                  final reservation = reservations[index];
                  final statusColor = getStatusColor(reservation.status);

                  return Container(
                    margin: const EdgeInsets.only(bottom: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(22),
                      color: Colors.white,
                      border: Border.all(
                        color: const Color(0xFFFFE5EC),
                        width: 1.2,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF1A1A1A).withOpacity(0.03),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // ENCABEZADO DE LA TARJETA (Estado / Id)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: statusColor.withOpacity(0.08),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: statusColor,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                translateStatus(
                                  reservation.status,
                                ).toUpperCase(),
                                style: TextStyle(
                                  color: statusColor,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 12,
                                  letterSpacing: 0.5,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                "#${reservation.id}",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: const Color(
                                    0xFF1A1A1A,
                                  ).withOpacity(0.4),
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // CUERPO PRINCIPAL DE LA TARJETA
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  // Imagen o Placeholder
                                  Container(
                                    width: 65,
                                    height: 65,
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(14),
                                      color: const Color(0xFFF9F6FF),
                                    ),
                                    child:
                                        reservation.servi?.image != null &&
                                            reservation.servi!.image!.isNotEmpty
                                        ? ClipRRect(
                                            borderRadius: BorderRadius.circular(
                                              14,
                                            ),
                                            child: Image.network(
                                              reservation.servi!.image!
                                                      .startsWith('http')
                                                  ? reservation.servi!.image!
                                                  : "${ApiConstants.baseUrl}/${reservation.servi!.image}",
                                              fit: BoxFit.cover,
                                              errorBuilder: (_, __, ___) =>
                                                  const Icon(
                                                    Icons.spa_rounded,
                                                    color: Color(0xFFFF4B72),
                                                  ),
                                            ),
                                          )
                                        : const Icon(
                                            Icons.spa_rounded,
                                            color: Color(0xFFFF4B72),
                                            size: 28,
                                          ),
                                  ),
                                  const SizedBox(width: 16),
                                  // Información del Servicio
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          reservation.servi?.name ?? "Servicio",
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w800,
                                            fontSize: 16,
                                            color: Color(0xFF1A1A1A),
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.calendar_today_rounded,
                                              size: 14,
                                              color: Colors.grey,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              formatDate(
                                                reservation.reservationDate,
                                              ),
                                              style: const TextStyle(
                                                color: Color(0xFF666666),
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 4),
                                        Row(
                                          children: [
                                            const Icon(
                                              Icons.access_time_rounded,
                                              size: 14,
                                              color: Colors.grey,
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              "${reservation.startTime} - ${reservation.endTime}",
                                              style: const TextStyle(
                                                color: Color(0xFF666666),
                                                fontSize: 13,
                                                fontWeight: FontWeight.w500,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 16),

                              // CONTENEDOR DE PRECIO TOTAL
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  color: const Color(0xFFF9F6FF),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      "Monto abonar:",
                                      style: TextStyle(
                                        color: Color(0xFF666666),
                                        fontSize: 13,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Text(
                                      "S/. ${reservation.finalPrice.toStringAsFixed(2)}",
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w800,
                                        fontSize: 16,
                                        color: Color(0xFFFF2A6D),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),

                              // SECCIÓN DE BOTONES
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          showReservationDetails(reservation),
                                      icon: const Icon(
                                        Icons.visibility_outlined,
                                        size: 16,
                                      ),
                                      label: const Text("Detalles"),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: const Color(
                                          0xFF1A1A1A,
                                        ),
                                        side: const BorderSide(
                                          color: Color(0xFFFFE5EC),
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 12,
                                        ),
                                        textStyle: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
    );
  }
}
