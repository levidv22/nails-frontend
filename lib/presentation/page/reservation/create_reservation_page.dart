import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nailuxe/data/models/reservation_location_model.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:nailuxe/data/models/reservation_model.dart';
import 'package:nailuxe/data/models/servi_model.dart';
import 'package:nailuxe/data/models/user_model.dart';
import 'package:nailuxe/data/services/auth_service.dart';
import 'package:nailuxe/data/services/reservation_service.dart';
import 'package:nailuxe/data/services/servi_service.dart';
import 'package:nailuxe/routing/app_router.dart';

class CreateReservationPage extends StatefulWidget {
  final ServiModel? selectedService;

  const CreateReservationPage({super.key, this.selectedService});

  @override
  State<CreateReservationPage> createState() => _CreateReservationPageState();
}

class _CreateReservationPageState extends State<CreateReservationPage> {
  final ReservationService _reservationService = ReservationService();
  final ServiService _serviService = ServiService();
  final AuthService _authService = AuthService();
  List<ServiModel> services = [];
  ServiModel? selectedService;
  DateTime selectedDate = DateTime.now();
  String selectedMode = "AT_HOME_ADMIN";
  List<String> availableSlots = [];
  String? selectedSlot;
  bool loadingServices = false;
  bool loadingSlots = false;
  bool creatingReservation = false;
  final double adminLat = -6.529878;
  final double adminLng = -76.344372;
  final String adminAddress = "Las Palmas 22200";
  String? clientMapsLink;
  String? clientCoordinates;

  @override
  void initState() {
    super.initState();
    selectedService = widget.selectedService;
    loadServices();
  }

  Future<void> loadServices() async {
    setState(() {
      loadingServices = true;
    });

    try {
      final response = await _serviService.getActiveServices();

      setState(() {
        services = response;

        if (selectedService == null && services.isNotEmpty) {
          selectedService = services.first;
        }
      });

      if (selectedService != null) {
        await loadSlots();
      }
    } catch (e) {
      showError(e.toString());
    }

    setState(() {
      loadingServices = false;
    });
  }

  Future<void> loadSlots() async {
    if (selectedService == null) return;

    setState(() {
      loadingSlots = true;
      selectedSlot = null;
    });

    try {
      final response = await _reservationService.getSlots(
        selectedDate,
        selectedService!.id!,
      );

      setState(() {
        availableSlots = response;
      });
    } catch (e) {
      showError(e.toString());
    }

    setState(() {
      loadingSlots = false;
    });
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFFFF4B72),
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Color(0xFF1A1A1A),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
      });

      await loadSlots();
    }
  }

  Future<void> openAdminMap() async {
    final Uri url = Uri.parse(
      "https://www.google.com/maps/search/?api=1&query=$adminLat,$adminLng",
    );

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      showError("No se pudo abrir Google Maps");
    }
  }

  Future<void> openClientMapPicker() async {
    final controller = TextEditingController();

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            "Pasos para tu ubicación",
            style: TextStyle(
              color: Color(0xFF1A1A1A),
              fontWeight: FontWeight.bold,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "1. Toca el botón de abajo para ir a Maps.\n"
                "2. Mantén presionado el punto de tu casa hasta que aparezca un marcador rojo.\n"
                "3. Copia los números de las coordenadas que aparecen en la barra de búsqueda superior (Ej: -6.529, -76.344).\n"
                "4. Regresa a esta pantalla y pégalos aquí.",
                style: TextStyle(
                  height: 1.5,
                  color: Color(0xFF555555),
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 20),
              Center(
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final Uri mapsUrl = Uri.parse("https://maps.google.com");
                    if (!await launchUrl(
                      mapsUrl,
                      mode: LaunchMode.externalApplication,
                    )) {
                      showError("No se pudo abrir Google Maps");
                    }
                  },
                  icon: const Icon(Icons.map_outlined, color: Colors.white),
                  label: const Text(
                    "1. Abrir Google Maps",
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFB983FF),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                    elevation: 0,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Pegar coordenadas aquí:",
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1A1A1A),
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: controller,
                maxLines: 1,
                style: const TextStyle(color: Color(0xFF1A1A1A)),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFFF9F6FF),
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 16,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFFFE5EC)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFFF4B72)),
                  ),
                  hintText: "-6.529878, -76.344372",
                  hintStyle: const TextStyle(color: Colors.grey),
                  prefixIcon: const Icon(
                    Icons.pin_drop,
                    color: Color(0xFFFF4B72),
                  ),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                "Cancelar",
                style: TextStyle(
                  color: Color(0xFF666666),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                final text = controller.text.trim();
                if (text.isEmpty) {
                  showError(
                    "Por favor, pega las coordenadas antes de guardar.",
                  );
                  return;
                }

                setState(() {
                  clientMapsLink = text;
                  clientCoordinates = "Ubicación enviada correctamente";
                });

                Navigator.pop(dialogContext);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF2A6D),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Text(
                "2. Guardar",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> createReservation() async {
    if (selectedService == null) {
      showError("Seleccione un servicio");
      return;
    }

    if (selectedSlot == null) {
      showError("Seleccione un horario");
      return;
    }

    if (selectedMode == "AT_HOME_CLIENT" && clientMapsLink == null) {
      showError("Debe seleccionar la ubicación del cliente");
      return;
    }

    setState(() {
      creatingReservation = true;
    });

    try {
      final userId = await _authService.getUserId();

      if (userId == null) {
        throw Exception("Usuario no autenticado");
      }

      final start = DateFormat("HH:mm").parse(selectedSlot!);

      final end = start.add(
        Duration(minutes: selectedService!.durationMinutes),
      );

      final reservation = ReservationModel(
        reservationDate: DateFormat("yyyy-MM-dd").format(selectedDate),
        startTime: selectedSlot!,
        endTime: DateFormat("HH:mm").format(end),
        status: "PENDING",
        serviceMode: selectedMode,
        basePrice: selectedService!.basePrice,
        discountAmount: 0,
        finalPrice: selectedService!.basePrice,
        client: UserModel(
          id: userId,
          fullName: "",
          phone: "",
          email: "",
          role: "CLIENT",
        ),
        servi: selectedService,
      );

      final ReservationLocationModel? location =
          selectedMode == "AT_HOME_CLIENT" ? _parseClientLocation() : null;

      await _reservationService.createReservation(reservation, location);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Reserva creada correctamente",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pushReplacementNamed(context, AppRouter.myReservations);
    } catch (e) {
      showError(e.toString());
    }

    setState(() {
      creatingReservation = false;
    });
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFFFF4B72),
        content: Text(
          message,
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat("dd/MM/yyyy").format(selectedDate);

    return Scaffold(
      backgroundColor: const Color(0xFFF9F6FF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF1A1A1A),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Crear Reserva",
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRouter.myReservations);
            },
            icon: const Icon(
              Icons.list_alt_rounded,
              color: Color(0xFFFF4B72),
              size: 26,
            ),
            tooltip: "Ver Historial",
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: loadingServices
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
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSectionTitle("Servicio requerido"),
                  const SizedBox(height: 12),

                  // Dropdown estilizado
                  DropdownButtonFormField<ServiModel>(
                    initialValue: selectedService,
                    icon: const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFFFF4B72),
                    ),
                    dropdownColor: Colors.white,
                    style: const TextStyle(
                      color: Color(0xFF1A1A1A),
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        vertical: 16,
                        horizontal: 16,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFFFE5EC),
                          width: 1.5,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFFF4B72),
                          width: 1.8,
                        ),
                      ),
                    ),
                    items: services.map((service) {
                      return DropdownMenuItem(
                        value: service,
                        child: Text(
                          "${service.name} - S/. ${service.basePrice}",
                        ),
                      );
                    }).toList(),
                    onChanged: (value) async {
                      setState(() {
                        selectedService = value;
                      });
                      await loadSlots();
                    },
                  ),

                  if (selectedService != null) ...[
                    const SizedBox(height: 14),
                    // Card Detalle del Servicio
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFFFE5EC),
                          width: 1,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1A1A1A).withOpacity(0.02),
                            blurRadius: 10,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                selectedService!.name,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF1A1A1A),
                                ),
                              ),
                              Text(
                                "S/. ${selectedService!.basePrice}",
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFFF4B72),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            selectedService!.description,
                            style: TextStyle(
                              color: const Color(0xFF1A1A1A).withOpacity(0.5),
                              fontSize: 13,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              const Icon(
                                Icons.timer_outlined,
                                size: 16,
                                color: Color(0xFFB983FF),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "Duración estimada: ${selectedService!.durationMinutes} min",
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFFB983FF),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 28),
                  _buildSectionTitle("Fecha de la Reserva"),
                  const SizedBox(height: 12),

                  // Selector de fecha
                  InkWell(
                    onTap: pickDate,
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFFFFE5EC),
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_month_rounded,
                            color: Color(0xFFFF4B72),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            formattedDate,
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.edit_calendar_rounded,
                            color: Colors.grey,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),
                  _buildSectionTitle("Modo del Servicio"),
                  const SizedBox(height: 12),

                  // Radio modificado a caja de selección elegante
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFFFFE5EC),
                        width: 1.5,
                      ),
                    ),
                    child: Column(
                      children: [
                        RadioListTile(
                          value: "AT_HOME_ADMIN",
                          groupValue: selectedMode,
                          activeColor: const Color(0xFFFF4B72),
                          title: const Text(
                            "Atención en local",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                              fontSize: 15,
                            ),
                          ),
                          subtitle: const Text(
                            "El cliente se dirige al establecimiento de Nailuxe",
                          ),
                          onChanged: (value) {
                            setState(() {
                              selectedMode = value.toString();
                            });
                          },
                        ),
                        const Divider(height: 1, color: Color(0xFFFFE5EC)),
                        RadioListTile(
                          value: "AT_HOME_CLIENT",
                          groupValue: selectedMode,
                          activeColor: const Color(0xFFFF4B72),
                          title: const Text(
                            "Atención a domicilio",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF1A1A1A),
                              fontSize: 15,
                            ),
                          ),
                          subtitle: const Text(
                            "La especialista se movilizará hasta tu ubicación",
                          ),
                          onChanged: (value) {
                            setState(() {
                              selectedMode = value.toString();
                            });
                          },
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // SECCIONES DE MAPA / UBICACIÓN
                  if (selectedMode == "AT_HOME_ADMIN") ...[
                    _buildSectionTitle("Ubicación del Local"),
                    const SizedBox(height: 12),
                    GestureDetector(
                      onTap: openAdminMap,
                      child: Container(
                        width: double.infinity,
                        height: 180,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                          image: DecorationImage(
                            image: NetworkImage(
                              "https://maps.googleapis.com/maps/api/staticmap?center=$adminLat,$adminLng&zoom=16&size=600x400&markers=color:red%7C$adminLat,$adminLng",
                            ),
                            fit: BoxFit.cover,
                          ),
                        ),
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(20),
                            color: Colors.black.withOpacity(0.3),
                          ),
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.location_on_rounded,
                                  color: Color(0xFFFF4B72),
                                  size: 48,
                                ),
                                SizedBox(height: 6),
                                Text(
                                  "Ver ubicación en Google Maps",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.storefront_outlined,
                            size: 16,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            adminAddress,
                            style: const TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  if (selectedMode == "AT_HOME_CLIENT") ...[
                    _buildSectionTitle("Ubicación del Cliente"),
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: const Color(0xFFFFE5EC),
                          width: 1.5,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.map_rounded,
                            size: 45,
                            color: Color(0xFFB983FF),
                          ),
                          const SizedBox(height: 10),
                          const Text(
                            "Fija las coordenadas exactas de atención",
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 14,
                              color: Color(0xFF1A1A1A),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(height: 16),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: openClientMapPicker,
                              icon: Icon(
                                Icons.location_searching_rounded,
                                color: clientMapsLink == null
                                    ? const Color(0xFFFF4B72)
                                    : Colors.white,
                                size: 18,
                              ),
                              label: Text(
                                clientMapsLink == null
                                    ? "Configurar Dirección"
                                    : "Modificar Ubicación",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: clientMapsLink == null
                                    ? const Color(0xFFFFE5EC)
                                    : const Color(0xFFB983FF),
                                foregroundColor: clientMapsLink == null
                                    ? const Color(0xFFFF4B72)
                                    : Colors.white,
                                elevation: 0,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                            ),
                          ),
                          if (clientMapsLink != null) ...[
                            const SizedBox(height: 14),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFE8F5E9),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Row(
                                children: [
                                  Icon(
                                    Icons.check_circle_rounded,
                                    color: Colors.green,
                                    size: 18,
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      "Coordenadas guardadas correctamente",
                                      style: TextStyle(
                                        color: Colors.green,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 28),
                  _buildSectionTitle("Horarios Disponibles"),
                  const SizedBox(height: 14),

                  if (loadingSlots)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFFFF2A6D),
                            ),
                          ),
                        ),
                      ),
                    ),

                  if (!loadingSlots && availableSlots.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFE5EC),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.info_outline_rounded,
                            color: Color(0xFFFF4B72),
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "No existen horarios disponibles para la fecha elegida.",
                              style: TextStyle(
                                color: Color(0xFFFF4B72),
                                fontWeight: FontWeight.bold,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (!loadingSlots && availableSlots.isNotEmpty)
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: availableSlots.map((slot) {
                        final selected = selectedSlot == slot;

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              selectedSlot = slot;
                            });
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? const Color(0xFFFF2A6D)
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFFFF2A6D)
                                    : const Color(0xFFFFE5EC),
                                width: 1.5,
                              ),
                              boxShadow: [
                                if (selected)
                                  BoxShadow(
                                    color: const Color(
                                      0xFFFF2A6D,
                                    ).withOpacity(0.2),
                                    blurRadius: 8,
                                    offset: const Offset(0, 4),
                                  )
                                else
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.02),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                              ],
                            ),
                            child: Text(
                              slot,
                              style: TextStyle(
                                color: selected
                                    ? Colors.white
                                    : const Color(0xFF1A1A1A),
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 40),

                  // ACCIÓN PRINCIPAL: Crear Reserva
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF4B72), Color(0xFFB983FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFFFF4B72).withOpacity(0.3),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: creatingReservation
                            ? null
                            : createReservation,
                        icon: creatingReservation
                            ? const SizedBox.shrink()
                            : const Icon(
                                Icons.check_circle_outline_rounded,
                                color: Colors.white,
                              ),
                        label: creatingReservation
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                "Confirmar Reserva",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 14),

                  // ACCIÓN SECUNDARIA: Ver mis reservas
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRouter.myReservations);
                      },
                      icon: const Icon(
                        Icons.list_alt_rounded,
                        color: Color(0xFFFF4B72),
                        size: 20,
                      ),
                      label: const Text(
                        "Ver Mis Reservas",
                        style: TextStyle(
                          color: Color(0xFF1A1A1A),
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      style: OutlinedButton.styleFrom(
                        side: const BorderSide(
                          color: Color(0xFFFFE5EC),
                          width: 1.5,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        backgroundColor: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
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

  ReservationLocationModel? _parseClientLocation() {
    if (clientMapsLink == null || clientMapsLink!.isEmpty) return null;

    final RegExp regExp = RegExp(r'([+-]?\d+\.\d+)\s*,\s*([+-]?\d+\.\d+)');
    final match = regExp.firstMatch(clientMapsLink!);

    if (match != null && match.groupCount >= 2) {
      final double latitude = double.parse(match.group(1)!);
      final double longitude = double.parse(match.group(2)!);

      return ReservationLocationModel(
        latitude: latitude,
        longitude: longitude,
        address: "Ubicación por coordenadas",
        referenceText: "Coordenadas del cliente: $latitude, $longitude",
      );
    }

    throw Exception(
      "Las coordenadas ingresadas no son válidas. Asegúrate de copiar el texto con formato numérico (ej: -6.123, -76.123).",
    );
  }
}
