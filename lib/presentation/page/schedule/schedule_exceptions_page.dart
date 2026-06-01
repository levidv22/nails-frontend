import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nailuxe/data/models/schedule_exception_model.dart';
import 'package:nailuxe/data/models/user_model.dart';
import 'package:nailuxe/data/models/weekly_schedule_model.dart';
import 'package:nailuxe/data/services/schedule_service.dart';
import 'package:nailuxe/data/services/auth_service.dart';
import 'package:nailuxe/data/services/user_service.dart';

class ScheduleExceptionsPage extends StatefulWidget {
  const ScheduleExceptionsPage({super.key});

  @override
  State<ScheduleExceptionsPage> createState() => _ScheduleExceptionsPageState();
}

class _ScheduleExceptionsPageState extends State<ScheduleExceptionsPage> {
  final ScheduleService _scheduleService = ScheduleService();
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  List<ScheduleExceptionModel> _exceptions = [];
  bool _isLoading = true;
  UserModel? _currentAdmin;

  // Listas locales temporales usadas exclusivamente para la previsualización interactiva del Modal
  List<WeeklyScheduleModel> _previewWeekly = [];
  List<ScheduleExceptionModel> _previewDayExceptions = [];
  bool _isPreviewLoading = false;

  @override
  void initState() {
    super.initState();
    _loadAdminAndExceptions();
  }

  Future<void> _loadAdminAndExceptions() async {
    setState(() => _isLoading = true);
    try {
      final userId = await _authService.getUserId();
      if (userId != null) {
        _currentAdmin = await _userService.getProfile(userId);
      }
      await _getExceptions();
    } catch (e) {
      _showSnackBar(e.toString(), const Color(0xFFFF4B72));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _getExceptions() async {
    final data = await _scheduleService.getExceptions();
    setState(() {
      _exceptions = data;
    });
  }

  String _getDayOfWeek(int weekday) {
    const days = [
      "MONDAY",
      "TUESDAY",
      "WEDNESDAY",
      "THURSDAY",
      "FRIDAY",
      "SATURDAY",
      "SUNDAY",
    ];
    return days[weekday - 1];
  }

  Future<void> _createBlockException(
    String date,
    String start,
    String end,
    String reason,
  ) async {
    if (_currentAdmin == null) return;
    setState(() => _isLoading = true);
    try {
      final exception = ScheduleExceptionModel(
        date: date,
        startTime: "$start:00",
        endTime: "$end:00",
        type: "BLOCK",
        reason: reason,
        admin: _currentAdmin,
      );
      await _scheduleService.createBlockException(exception);
      _showSnackBar("Bloqueo registrado con éxito", Colors.green);
      await _getExceptions();
    } catch (e) {
      _showSnackBar(e.toString(), const Color(0xFFFF4B72));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _createCustomAvailableException(
    String date,
    String start,
    String end,
    String reason,
  ) async {
    if (_currentAdmin == null) return;
    setState(() => _isLoading = true);
    try {
      final exception = ScheduleExceptionModel(
        date: date,
        startTime: "$start:00",
        endTime: "$end:00",
        type: "CUSTOM_AVAILABLE",
        reason: reason,
        admin: _currentAdmin,
      );
      await _scheduleService.createCustomAvailableException(exception);
      _showSnackBar("Horario disponible extra creado", Colors.green);
      await _getExceptions();
    } catch (e) {
      _showSnackBar(e.toString(), const Color(0xFFFF4B72));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteException(int id) async {
    setState(() => _isLoading = true);
    try {
      await _scheduleService.deleteException(id);
      _showSnackBar("Excepción eliminada correctamente", Colors.green);
      await _getExceptions();
    } catch (e) {
      _showSnackBar(e.toString(), const Color(0xFFFF4B72));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  void _showSnackBar(String msg, Color bg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          msg,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: bg,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  void _showExceptionDialog(bool isBlock) {
    DateTime selectedDate = DateTime.now();
    TimeOfDay startTime = const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = const TimeOfDay(hour: 18, minute: 0);
    final TextEditingController reasonController = TextEditingController();

    // Lógica interna reactiva e inmediata para sincronizar los horarios base y excepciones del día elegido
    Future<void> updateModalPreview(
      DateTime date,
      StateSetter setDialogState,
    ) async {
      setDialogState(() {
        _isPreviewLoading = true;
      });
      try {
        final dayName = _getDayOfWeek(date.weekday);
        final weeklyData = await _scheduleService.getSchedulesByDay(dayName);
        final allExceptions = await _scheduleService.getExceptions();

        setDialogState(() {
          _previewWeekly = weeklyData.where((w) => w.active == true).toList();
          _previewDayExceptions = allExceptions.where((e) {
            return e.date == date.toIso8601String().split('T')[0];
          }).toList();
        });
      } catch (_) {}
      setDialogState(() {
        _isPreviewLoading = false;
      });
    }

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          // Desencadenar la carga inicial inmediatamente tras renderizar el primer frame del diálogo
          if (_previewWeekly.isEmpty &&
              _previewDayExceptions.isEmpty &&
              !_isPreviewLoading) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              updateModalPreview(selectedDate, setDialogState);
            });
          }

          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            title: Row(
              children: [
                Icon(
                  isBlock ? Icons.block_rounded : Icons.more_time_rounded,
                  color: isBlock
                      ? const Color(0xFFFF4B72)
                      : const Color(0xFFB983FF),
                  size: 26,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    isBlock ? "Crear Bloqueo Extra" : "Agregar Disponibilidad",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 420,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Selector de fecha estilizado
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        "Fecha seleccionada",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF666666),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        DateFormat('dd/MM/yyyy').format(selectedDate),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      trailing: const Icon(
                        Icons.calendar_today_rounded,
                        color: Color(0xFFFF4B72),
                        size: 22,
                      ),
                      onTap: () async {
                        final d = await showDatePicker(
                          context: context,
                          initialDate: selectedDate,
                          firstDate: DateTime.now(),
                          lastDate: DateTime.now().add(
                            const Duration(days: 365),
                          ),
                        );
                        if (d != null) {
                          setDialogState(() => selectedDate = d);
                          await updateModalPreview(d, setDialogState);
                        }
                      },
                    ),
                    const SizedBox(height: 12),

                    // MONITOR INTERACTIVO DE DISPONIBILIDAD DEL DÍA SELECTO
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF9F6FF),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: const Color(0xFFFFE5EC)),
                      ),
                      child: _isPreviewLoading
                          ? const Center(
                              child: Padding(
                                padding: EdgeInsets.all(8.0),
                                child: SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Color(0xFFFF2A6D),
                                    ),
                                  ),
                                ),
                              ),
                            )
                          : Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Horarios Base Regulados:",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Color(0xFF1A1A1A),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _previewWeekly.isEmpty
                                    ? const Text(
                                        "No hay turnos fijos hoy",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF666666),
                                          fontStyle: FontStyle.italic,
                                        ),
                                      )
                                    : Wrap(
                                        spacing: 6,
                                        runSpacing: 4,
                                        children: _previewWeekly.map((w) {
                                          return Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 4,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: const Color(0xFFFFE5EC),
                                              ),
                                            ),
                                            child: Text(
                                              "${w.startTime.substring(0, 5)} - ${w.endTime.substring(0, 5)}",
                                              style: const TextStyle(
                                                color: Color(0xFFB983FF),
                                                fontWeight: FontWeight.bold,
                                                fontSize: 12,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ),
                                const Padding(
                                  padding: EdgeInsets.only(top: 12),
                                  child: Divider(
                                    height: 1,
                                    color: Color(0xFFFFE5EC),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                const Text(
                                  "Excepciones del Día:",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 13,
                                    color: Color(0xFF1A1A1A),
                                  ),
                                ),
                                const SizedBox(height: 6),
                                _previewDayExceptions.isEmpty
                                    ? const Text(
                                        "Ninguna registrada para hoy",
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF666666),
                                          fontStyle: FontStyle.italic,
                                        ),
                                      )
                                    : Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: _previewDayExceptions.map((
                                          e,
                                        ) {
                                          final isBlk = e.type == "BLOCK";
                                          return Padding(
                                            padding: const EdgeInsets.symmetric(
                                              vertical: 2,
                                            ),
                                            child: Row(
                                              children: [
                                                Icon(
                                                  Icons.circle,
                                                  size: 8,
                                                  color: isBlk
                                                      ? const Color(0xFFFF4B72)
                                                      : Colors.green,
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  "[${isBlk ? 'Bloqueado' : 'Agregado'}] ${e.startTime.substring(0, 5)} - ${e.endTime.substring(0, 5)}",
                                                  style: TextStyle(
                                                    color: isBlk
                                                        ? const Color(
                                                            0xFFFF4B72,
                                                          )
                                                        : Colors.green,
                                                    fontWeight: FontWeight.w600,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          );
                                        }).toList(),
                                      ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 16),

                    // RANGOS HORARIOS A CONFIGURAR
                    Row(
                      children: [
                        Expanded(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              "Hora Inicio",
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF666666),
                              ),
                            ),
                            subtitle: Text(
                              startTime.format(context),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.access_time_rounded,
                              size: 18,
                              color: Color(0xFFB983FF),
                            ),
                            onTap: () async {
                              final t = await showTimePicker(
                                context: context,
                                initialTime: startTime,
                              );
                              if (t != null)
                                setDialogState(() => startTime = t);
                            },
                          ),
                        ),
                        Expanded(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: const Text(
                              "Hora Fin",
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF666666),
                              ),
                            ),
                            subtitle: Text(
                              endTime.format(context),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            trailing: const Icon(
                              Icons.access_time_rounded,
                              size: 18,
                              color: Color(0xFFB983FF),
                            ),
                            onTap: () async {
                              final t = await showTimePicker(
                                context: context,
                                initialTime: endTime,
                              );
                              if (t != null) setDialogState(() => endTime = t);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: reasonController,
                      style: const TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                      decoration: InputDecoration(
                        labelText: "Motivo o Razón",
                        labelStyle: const TextStyle(
                          color: Color(0xFF666666),
                          fontSize: 13,
                        ),
                        filled: true,
                        fillColor: const Color(0xFFF9F6FF),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFFFE5EC),
                          ),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(
                            color: Color(0xFFFF4B72),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  _previewWeekly.clear();
                  _previewDayExceptions.clear();
                  Navigator.pop(context);
                },
                child: const Text(
                  "Cancelar",
                  style: TextStyle(
                    color: Color(0xFF888888),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  final dateStr = selectedDate.toIso8601String().split('T')[0];
                  final startStr =
                      "${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}";
                  final endStr =
                      "${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}";
                  final reason = reasonController.text.trim();

                  _previewWeekly.clear();
                  _previewDayExceptions.clear();
                  Navigator.pop(context);

                  if (isBlock) {
                    _createBlockException(dateStr, startStr, endStr, reason);
                  } else {
                    _createCustomAvailableException(
                      dateStr,
                      startStr,
                      endStr,
                      reason,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF2A6D),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                ),
                child: const Text(
                  "Guardar",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ],
          );
        },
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
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Color(0xFF1A1A1A),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Excepciones de Horario",
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFFF4B72)),
            onPressed: _getExceptions,
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: SizedBox(
                width: 30,
                height: 30,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF2A6D)),
                ),
              ),
            )
          : _exceptions.isEmpty
          ? Center(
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
                      Icons.event_busy_rounded,
                      size: 50,
                      color: Color(0xFFFF4B72),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "No hay excepciones registradas",
                    style: TextStyle(
                      color: Color(0xFF1A1A1A),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(
                left: 24,
                right: 24,
                top: 10,
                bottom: 90,
              ),
              physics: const BouncingScrollPhysics(),
              itemCount: _exceptions.length,
              itemBuilder: (context, index) {
                final item = _exceptions[index];
                final isBlock = item.type == "BLOCK";

                return Container(
                  margin: const EdgeInsets.only(bottom: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isBlock
                          ? const Color(0xFFFFE5EC)
                          : const Color(0xFFE8F5E9),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1A1A1A).withOpacity(0.02),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                    title: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: isBlock
                                ? const Color(0xFFFFE5EC)
                                : const Color(0xFFE8F5E9),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            isBlock ? "Bloqueado" : "Agregado",
                            style: TextStyle(
                              color: isBlock
                                  ? const Color(0xFFFF4B72)
                                  : Colors.green.shade700,
                              fontWeight: FontWeight.bold,
                              fontSize: 11,
                              letterSpacing: 0.3,
                            ),
                          ),
                        ),
                        const Spacer(),
                        Text(
                          item.date,
                          style: TextStyle(
                            color: const Color(0xFF1A1A1A).withOpacity(0.4),
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            const Icon(
                              Icons.access_time_rounded,
                              size: 16,
                              color: Color(0xFFB983FF),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              "Rango: ${item.startTime.substring(0, 5)} - ${item.endTime.substring(0, 5)}",
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF1A1A1A),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                        if (item.reason.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            "Motivo: ${item.reason}",
                            style: const TextStyle(
                              color: Color(0xFF666666),
                              fontSize: 13,
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFFF4B72),
                        size: 24,
                      ),
                      onPressed: () => _deleteException(item.id!),
                    ),
                  ),
                );
              },
            ),
      // BOTONERA FLOTANTE DE ACCIÓN AVANZADA (Elegante e Intuitiva)
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(left: 32),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            FloatingActionButton.extended(
              heroTag: "btn_block",
              onPressed: () => _showExceptionDialog(true),
              backgroundColor: const Color(0xFFFF4B72),
              elevation: 4,
              icon: const Icon(Icons.block_rounded, color: Colors.white),
              label: const Text(
                "Bloquear Horas",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(width: 14),
            Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(100),
                gradient: const LinearGradient(
                  colors: [Color(0xFFFF4B72), Color(0xFFB983FF)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFFFF4B72).withOpacity(0.3),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: FloatingActionButton.extended(
                heroTag: "btn_avail",
                onPressed: () => _showExceptionDialog(false),
                backgroundColor: Colors.transparent,
                elevation: 0,
                focusElevation: 0,
                highlightElevation: 0,
                hoverElevation: 0,
                icon: const Icon(Icons.more_time_rounded, color: Colors.white),
                label: const Text(
                  "Agregar Horas",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
