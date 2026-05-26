import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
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
    final Uri mapsUrl = Uri.parse("https://www.google.com/maps");

    final opened = await launchUrl(
      mapsUrl,
      mode: LaunchMode.externalApplication,
    );

    if (!opened) {
      showError("No se pudo abrir Google Maps");
      return;
    }

    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (_) {
        final controller = TextEditingController();

        return AlertDialog(
          title: const Text("Pegar ubicación"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                "1. Abra Google Maps\n"
                "2. Mantenga presionado el punto exacto\n"
                "3. Pulse Compartir\n"
                "4. Copie el enlace\n"
                "5. Péguelo aquí",
              ),

              const SizedBox(height: 20),

              TextField(
                controller: controller,
                maxLines: 4,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "https://maps.app.goo.gl/...",
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              onPressed: () {
                if (controller.text.trim().isEmpty) {
                  return;
                }

                setState(() {
                  clientMapsLink = controller.text.trim();

                  clientCoordinates = "Ubicación enviada correctamente";
                });

                Navigator.pop(context);
              },
              child: const Text("Guardar"),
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

      await _reservationService.createReservation(reservation);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text("Reserva creada correctamente"),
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
      SnackBar(backgroundColor: Colors.red, content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final formattedDate = DateFormat("dd/MM/yyyy").format(selectedDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Crear Reserva"),
        actions: [
          IconButton(
            onPressed: () {
              Navigator.pushNamed(context, AppRouter.myReservations);
            },
            icon: const Icon(Icons.list_alt),
          ),
        ],
      ),

      body: loadingServices
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Servicio",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  DropdownButtonFormField<ServiModel>(
                    initialValue: selectedService,

                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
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

                  const SizedBox(height: 20),
                  if (selectedService != null)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              selectedService!.name,
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            const SizedBox(height: 10),

                            Text(selectedService!.description),

                            const SizedBox(height: 10),

                            Text(
                              "Duración: ${selectedService!.durationMinutes} min",
                            ),

                            Text("Precio: S/. ${selectedService!.basePrice}"),
                          ],
                        ),
                      ),
                    ),

                  const SizedBox(height: 25),
                  const Text(
                    "Fecha",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  InkWell(
                    onTap: pickDate,
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        border: Border.all(),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.calendar_month),

                          const SizedBox(width: 10),

                          Text(formattedDate),
                        ],
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),
                  const Text(
                    "Modo del Servicio",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  RadioListTile(
                    value: "AT_HOME_ADMIN",
                    groupValue: selectedMode,
                    title: const Text("Atención en local"),
                    subtitle: const Text("El cliente se dirige al local"),
                    onChanged: (value) {
                      setState(() {
                        selectedMode = value.toString();
                      });
                    },
                  ),

                  RadioListTile(
                    value: "AT_HOME_CLIENT",
                    groupValue: selectedMode,
                    title: const Text("Atención a domicilio"),
                    subtitle: const Text("La especialista irá al domicilio"),
                    onChanged: (value) {
                      setState(() {
                        selectedMode = value.toString();
                      });
                    },
                  ),

                  const SizedBox(height: 20),
                  if (selectedMode == "AT_HOME_ADMIN")
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Ubicación del Local",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        GestureDetector(
                          onTap: openAdminMap,
                          child: Container(
                            width: double.infinity,
                            height: 220,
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
                                      Icons.location_on,
                                      color: Colors.red,
                                      size: 55,
                                    ),

                                    SizedBox(height: 8),

                                    Text(
                                      "Abrir ubicación en Google Maps",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          adminAddress,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                  if (selectedMode == "AT_HOME_CLIENT")
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Ubicación del Cliente",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: Colors.grey),
                          ),

                          child: Column(
                            children: [
                              const Icon(
                                Icons.map,
                                size: 55,
                                color: Colors.blue,
                              ),

                              const SizedBox(height: 10),

                              const Text(
                                "Seleccione la ubicación exacta de atención",
                                textAlign: TextAlign.center,
                              ),

                              const SizedBox(height: 18),

                              SizedBox(
                                width: double.infinity,
                                height: 52,
                                child: ElevatedButton.icon(
                                  onPressed: openClientMapPicker,
                                  icon: const Icon(Icons.location_searching),
                                  label: Text(
                                    clientMapsLink == null
                                        ? "Seleccionar Ubicación"
                                        : "Cambiar Ubicación",
                                  ),
                                ),
                              ),

                              if (clientMapsLink != null) ...[
                                const SizedBox(height: 15),

                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),

                                  child: const Row(
                                    children: [
                                      Icon(
                                        Icons.check_circle,
                                        color: Colors.green,
                                      ),

                                      SizedBox(width: 10),

                                      Expanded(
                                        child: Text(
                                          "Ubicación registrada correctamente",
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
                    ),

                  const SizedBox(height: 30),

                  const Text(
                    "Horarios Disponibles",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 15),

                  if (loadingSlots)
                    const Center(child: CircularProgressIndicator()),

                  if (!loadingSlots && availableSlots.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        "No existen horarios disponibles para esta fecha.",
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
                            duration: const Duration(milliseconds: 250),

                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 14,
                            ),

                            decoration: BoxDecoration(
                              color: selected ? Colors.black : Colors.white,

                              borderRadius: BorderRadius.circular(14),

                              border: Border.all(),
                            ),

                            child: Text(
                              slot,
                              style: TextStyle(
                                color: selected ? Colors.white : Colors.black,

                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),

                  const SizedBox(height: 35),
                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: ElevatedButton.icon(
                      onPressed: creatingReservation ? null : createReservation,

                      icon: const Icon(Icons.check_circle),

                      label: creatingReservation
                          ? const SizedBox(
                              height: 24,
                              width: 24,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text("Crear Reserva"),
                    ),
                  ),

                  const SizedBox(height: 15),

                  SizedBox(
                    width: double.infinity,
                    height: 55,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pushNamed(context, AppRouter.myReservations);
                      },

                      icon: const Icon(Icons.list_alt),

                      label: const Text("Ver Mis Reservas"),
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
    );
  }
}
