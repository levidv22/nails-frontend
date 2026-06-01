import 'package:flutter/material.dart';
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/data/models/servi_model.dart';
import 'package:nailuxe/data/services/servi_service.dart';
import 'package:nailuxe/routing/app_router.dart';

class ServicesListPage extends StatefulWidget {
  const ServicesListPage({super.key});

  @override
  State<ServicesListPage> createState() => _ServicesListPageState();
}

class _ServicesListPageState extends State<ServicesListPage> {
  final ServiService _serviService = ServiService();
  final String baseUrl = ApiConstants.baseUrl;

  bool isLoading = true;
  List<ServiModel> services = [];

  @override
  void initState() {
    super.initState();
    loadServices();
  }

  Future<void> loadServices() async {
    setState(() {
      isLoading = true;
    });

    try {
      final response = await _serviService.getActiveServices();
      setState(() {
        services = response;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF9F6FF,
      ), // Fondo sutil premium lila/blanco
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
          "Servicios Disponibles",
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
              child: isLoading
                  ? const Center(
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
                    )
                  : services.isEmpty
                  ? _emptyView()
                  : RefreshIndicator(
                      color: const Color(0xFFFF2A6D),
                      backgroundColor: Colors.white,
                      onRefresh: loadServices,
                      child: ListView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 10,
                        ),
                        itemCount: services.length,
                        physics: const BouncingScrollPhysics(),
                        itemBuilder: (context, index) {
                          final service = services[index];

                          return Container(
                            margin: const EdgeInsets.only(bottom: 24),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(
                                color: const Color(0xFFFFE5EC),
                                width: 1.5,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFF1A1A1A,
                                  ).withOpacity(0.04),
                                  blurRadius: 16,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                // SECCIÓN DE IMAGEN CON BORDE REDONDEADO SUPERIOR
                                ClipRRect(
                                  borderRadius: const BorderRadius.vertical(
                                    top: Radius.circular(22),
                                  ),
                                  child:
                                      service.image != null &&
                                          service.image!.isNotEmpty
                                      ? Image.network(
                                          service.image!.startsWith('http')
                                              ? service.image!
                                              : "${ApiConstants.baseUrl}/${service.image}",
                                          height: 200,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, __, ___) =>
                                              _imagePlaceholder(),
                                        )
                                      : _imagePlaceholder(),
                                ),

                                // CONTENIDO DE LA TARJETA
                                Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Text(
                                              service.name,
                                              style: const TextStyle(
                                                color: Color(0xFF1A1A1A),
                                                fontSize: 20,
                                                fontWeight: FontWeight.w800,
                                              ),
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          // Contenedor del precio con el gradiente característico
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 14,
                                              vertical: 8,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              gradient: const LinearGradient(
                                                colors: [
                                                  Color(0xFFFF4B72),
                                                  Color(0xFFB983FF),
                                                ],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                            ),
                                            child: Text(
                                              "S/ ${service.basePrice.toStringAsFixed(2)}",
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                                fontSize: 15,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        service.description,
                                        style: TextStyle(
                                          color: const Color(
                                            0xFF1A1A1A,
                                          ).withOpacity(0.6),
                                          height: 1.4,
                                          fontSize: 14,
                                        ),
                                      ),
                                      const SizedBox(height: 20),

                                      // FILA DE ACCIONES
                                      Row(
                                        children: [
                                          // Indicador de duración
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 10,
                                            ),
                                            decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                              color: const Color(
                                                0xFFFFE5EC,
                                              ).withOpacity(0.5),
                                            ),
                                            child: Row(
                                              children: [
                                                const Icon(
                                                  Icons.timer_outlined,
                                                  color: Color(0xFFFF4B72),
                                                  size: 18,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  "${service.durationMinutes} min",
                                                  style: const TextStyle(
                                                    color: Color(0xFFFF4B72),
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          // Botón Ver Disponibilidad
                                          IconButton(
                                            onPressed: () {
                                              Navigator.pushNamed(
                                                context,
                                                AppRouter.availability,
                                              );
                                            },
                                            icon: const Icon(
                                              Icons.calendar_today_rounded,
                                              size: 20,
                                            ),
                                            color: const Color(
                                              0xFF1A1A1A,
                                            ).withOpacity(0.6),
                                            tooltip: "Ver Disponibilidad",
                                            style: IconButton.styleFrom(
                                              backgroundColor: const Color(
                                                0xFFF0E6FF,
                                              ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                              padding: const EdgeInsets.all(12),
                                            ),
                                          ),
                                          const Spacer(),
                                          // Botón principal de reserva (CTA)
                                          ElevatedButton(
                                            onPressed: () {
                                              Navigator.pushNamed(
                                                context,
                                                AppRouter.createReservation,
                                                arguments: {
                                                  "serviceId": service.id,
                                                  "serviceName": service.name,
                                                  "price": service.basePrice,
                                                  "duration":
                                                      service.durationMinutes,
                                                },
                                              );
                                            },
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: const Color(
                                                0xFFFF2A6D,
                                              ),
                                              foregroundColor: Colors.white,
                                              elevation: 0,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 18,
                                                    vertical: 14,
                                                  ),
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(14),
                                              ),
                                            ),
                                            child: const Text(
                                              "Reservar",
                                              style: TextStyle(
                                                fontWeight: FontWeight.bold,
                                                fontSize: 14,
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
            ),
          ],
        ),
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      height: 200,
      width: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFF4B72), Color(0xFFB983FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.spa_rounded, color: Colors.white, size: 60),
      ),
    );
  }

  Widget _emptyView() {
    return Center(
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
                Icons.design_services_rounded,
                size: 70,
                color: Color(0xFFFF4B72),
              ),
            ),
            const SizedBox(height: 24),
            const Text(
              "No existen servicios activos",
              style: TextStyle(
                color: Color(0xFF1A1A1A),
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              "Los servicios registrados por el administrador aparecerán aquí pronto.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: const Color(0xFF1A1A1A).withOpacity(0.5),
                fontSize: 14,
                height: 1.4,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
