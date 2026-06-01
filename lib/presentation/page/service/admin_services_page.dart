import 'package:flutter/material.dart';
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/core/utils/service_dialog.dart';
import 'package:nailuxe/data/models/servi_model.dart';
import 'package:nailuxe/data/services/servi_service.dart';

class AdminServicesPage extends StatefulWidget {
  const AdminServicesPage({super.key});

  @override
  State<AdminServicesPage> createState() => _AdminServicesPageState();
}

class _AdminServicesPageState extends State<AdminServicesPage> {
  final ServiService _service = ServiService();
  final String baseUrl = ApiConstants.baseUrl;

  late Future<List<ServiModel>> _futureServices;

  @override
  void initState() {
    super.initState();
    _loadServices();
  }

  void _loadServices() {
    _futureServices = _service.getActiveServices();
  }

  Future<void> _refresh() async {
    setState(() {
      _loadServices();
    });
  }

  Future<void> _deleteService(int id) async {
    try {
      await _service.deleteService(id);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Servicio eliminado correctamente",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );

      _refresh();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFFFF4B72),
          content: Text(
            e.toString(),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _openForm({ServiModel? servi}) {
    showDialog(
      context: context,
      builder: (_) => ServiceDialog(service: servi, onSuccess: _refresh),
    );
  }

  String _buildImage(String? image) {
    if (image == null || image.isEmpty) {
      return "";
    }
    return "${ApiConstants.baseUrl}/$image";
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
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF1A1A1A),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Administrar Servicios",
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontSize: 22,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: false,
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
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
        child: FloatingActionButton(
          onPressed: () => _openForm(),
          backgroundColor: Colors.transparent,
          elevation: 0,
          highlightElevation: 0,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
      body: FutureBuilder<List<ServiModel>>(
        future: _futureServices,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF2A6D)),
                ),
              ),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  snapshot.error.toString(),
                  style: const TextStyle(
                    color: Color(0xFFFF4B72),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }

          final services = snapshot.data ?? [];

          if (services.isEmpty) {
            return Center(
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
                      Icons.layers_clear_outlined,
                      size: 60,
                      color: Color(0xFFFF4B72),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "No existen servicios registrados",
                    style: TextStyle(
                      color: Color(0xFF1A1A1A),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            color: const Color(0xFFFF2A6D),
            backgroundColor: Colors.white,
            onRefresh: _refresh,
            child: ListView.builder(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 10,
                bottom: 90,
              ),
              itemCount: services.length,
              physics: const BouncingScrollPhysics(),
              itemBuilder: (_, index) {
                final service = services[index];

                return Container(
                  margin: const EdgeInsets.only(bottom: 18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(22),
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
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        // IMAGEN DEL SERVICIO MINIATURA
                        ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child:
                              service.image != null && service.image!.isNotEmpty
                              ? Image.network(
                                  _buildImage(service.image),
                                  width: 85,
                                  height: 85,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) =>
                                      _imagePlaceholder(),
                                )
                              : _imagePlaceholder(),
                        ),
                        const SizedBox(width: 16),

                        // DETALLES DEL SERVICIO
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                service.name,
                                style: const TextStyle(
                                  color: Color(0xFF1A1A1A),
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                service.description,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: const Color(
                                    0xFF1A1A1A,
                                  ).withOpacity(0.5),
                                  fontSize: 13,
                                  height: 1.3,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(
                                        0xFFFFE5EC,
                                      ).withOpacity(0.5),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        const Icon(
                                          Icons.timer_outlined,
                                          size: 14,
                                          color: Color(0xFFFF4B72),
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          "${service.durationMinutes} min",
                                          style: const TextStyle(
                                            color: Color(0xFFFF4B72),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 11,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    "S/. ${service.basePrice.toStringAsFixed(2)}",
                                    style: const TextStyle(
                                      color: Color(0xFFFF2A6D),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),

                        // BOTONES DE CONTROL DE GESTIÓN (EDITAR / BORRAR)
                        Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit_outlined,
                                color: Color(0xFFB983FF),
                                size: 22,
                              ),
                              onPressed: () => _openForm(servi: service),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(8),
                              tooltip: "Editar Servicio",
                            ),
                            const SizedBox(height: 4),
                            IconButton(
                              icon: const Icon(
                                Icons.delete_outline_rounded,
                                color: Color(0xFFFF4B72),
                                size: 22,
                              ),
                              onPressed: () => _deleteService(service.id!),
                              constraints: const BoxConstraints(),
                              padding: const EdgeInsets.all(8),
                              tooltip: "Eliminar Servicio",
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      width: 85,
      height: 85,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFFFFE5EC), Color(0xFFF0E6FF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: const Center(
        child: Icon(Icons.spa_rounded, color: Color(0xFFFF4B72), size: 28),
      ),
    );
  }
}
