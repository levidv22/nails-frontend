import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nailuxe/data/models/weekly_schedule_model.dart';
import 'package:nailuxe/data/models/user_model.dart';
import 'package:nailuxe/data/services/schedule_service.dart';
import 'package:nailuxe/data/services/auth_service.dart';
import 'package:nailuxe/data/services/user_service.dart';
import 'package:nailuxe/routing/app_router.dart';

class WeeklySchedulePage extends StatefulWidget {
  const WeeklySchedulePage({super.key});

  @override
  State<WeeklySchedulePage> createState() => _WeeklySchedulePageState();
}

class _WeeklySchedulePageState extends State<WeeklySchedulePage> {
  final ScheduleService _scheduleService = ScheduleService();
  final AuthService _authService = AuthService();
  final UserService _userService = UserService();

  List<WeeklyScheduleModel> _schedules = [];
  bool _isLoading = true;
  UserModel? _currentAdmin;

  final List<Map<String, String>> _daysOfWeek = [
    {'en': 'MONDAY', 'es': 'Lunes'},
    {'en': 'TUESDAY', 'es': 'Martes'},
    {'en': 'WEDNESDAY', 'es': 'Miércoles'},
    {'en': 'THURSDAY', 'es': 'Jueves'},
    {'en': 'FRIDAY', 'es': 'Viernes'},
    {'en': 'SATURDAY', 'es': 'Sábado'},
    {'en': 'SUNDAY', 'es': 'Domingo'},
  ];

  String _translateDayToEs(String dayEn) {
    final found = _daysOfWeek.firstWhere(
      (d) => d['en'] == dayEn,
      orElse: () => {'es': dayEn},
    );
    return found['es']!;
  }

  @override
  void initState() {
    super.initState();
    _loadAdminAndSchedules();
  }

  Future<void> _loadAdminAndSchedules() async {
    setState(() => _isLoading = true);
    try {
      final userId = await _authService.getUserId();
      if (userId != null) {
        _currentAdmin = await _userService.getProfile(userId);
      }
      await _fetchAllSchedules();
    } catch (e) {
      _showSnackBar(e.toString(), const Color(0xFFFF4B72));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _fetchAllSchedules() async {
    final data = await _scheduleService.getAllSchedules();
    setState(() {
      _schedules = data.where((element) => element.active == true).toList();
    });
  }

  Future<void> _getSchedulesByDay(String day) async {
    setState(() => _isLoading = true);
    try {
      final data = await _scheduleService.getSchedulesByDay(day);
      setState(() {
        _schedules = data.where((element) => element.active == true).toList();
      });
    } catch (e) {
      _showSnackBar(e.toString(), const Color(0xFFFF4B72));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _createWeeklySchedule(
    String day,
    String start,
    String end,
  ) async {
    if (_currentAdmin == null) return;
    setState(() => _isLoading = true);
    try {
      final newSchedule = WeeklyScheduleModel(
        dayOfWeek: day,
        startTime: "$start:00",
        endTime: "$end:00",
        admin: _currentAdmin,
      );
      await _scheduleService.createWeeklySchedule(newSchedule);
      _showSnackBar("Horario creado exitosamente", Colors.green);
      await _fetchAllSchedules();
    } catch (e) {
      _showSnackBar(e.toString(), const Color(0xFFFF4B72));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _updateWeeklySchedule(
    int id,
    String day,
    String start,
    String end,
  ) async {
    setState(() => _isLoading = true);
    try {
      final updatedSchedule = WeeklyScheduleModel(
        id: id,
        dayOfWeek: day,
        startTime: start.length == 5 ? "$start:00" : start,
        endTime: end.length == 5 ? "$end:00" : end,
        admin: _currentAdmin,
      );
      await _scheduleService.updateWeeklySchedule(id, updatedSchedule);
      _showSnackBar("Horario actualizado correctamente", Colors.green);
      await _fetchAllSchedules();
    } catch (e) {
      _showSnackBar(e.toString(), const Color(0xFFFF4B72));
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _disableWeeklySchedule(int id) async {
    setState(() => _isLoading = true);
    try {
      await _scheduleService.disableWeeklySchedule(id);
      _showSnackBar(
        "Horario deshabilitado correctamente",
        const Color(0xFFFF2A6D),
      );
      await _fetchAllSchedules();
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

  void _confirmDisableDialog(int id, String day, String range) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(
              Icons.warning_amber_rounded,
              color: Color(0xFFFF4B72),
              size: 28,
            ),
            SizedBox(width: 12),
            Text(
              "¿Deshabilitar Horario?",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Color(0xFF1A1A1A),
              ),
            ),
          ],
        ),
        content: Text(
          "¿Estás seguro de que deseas desactivar el horario de los días $day en el rango de $range? Ya no estará disponible.",
          style: const TextStyle(
            color: Color(0xFF666666),
            fontSize: 14,
            height: 1.4,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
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
              Navigator.pop(context);
              _disableWeeklySchedule(id);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF2A6D),
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            ),
            child: const Text(
              "Deshabilitar",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  void _showScheduleDialog({WeeklyScheduleModel? schedule}) {
    String selectedDay = schedule?.dayOfWeek ?? _daysOfWeek.first['en']!;
    TimeOfDay startTime = schedule != null
        ? TimeOfDay(
            hour: int.parse(schedule.startTime.split(':')[0]),
            minute: int.parse(schedule.startTime.split(':')[1]),
          )
        : const TimeOfDay(hour: 9, minute: 0);
    TimeOfDay endTime = schedule != null
        ? TimeOfDay(
            hour: int.parse(schedule.endTime.split(':')[0]),
            minute: int.parse(schedule.endTime.split(':')[1]),
          )
        : const TimeOfDay(hour: 18, minute: 0);

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: Text(
            schedule == null
                ? "Nuevo Horario Semanal"
                : "Editar Horario Semanal",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF1A1A1A),
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: selectedDay,
                style: const TextStyle(
                  color: Color(0xFF1A1A1A),
                  fontWeight: FontWeight.w600,
                  fontSize: 15,
                ),
                dropdownColor: Colors.white,
                icon: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: Color(0xFFFF4B72),
                ),
                items: _daysOfWeek
                    .map(
                      (d) => DropdownMenuItem(
                        value: d['en']!,
                        child: Text(d['es']!),
                      ),
                    )
                    .toList(),
                onChanged: (val) => setDialogState(() => selectedDay = val!),
                decoration: InputDecoration(
                  labelText: "Día de la semana",
                  labelStyle: const TextStyle(color: Color(0xFF666666)),
                  filled: true,
                  fillColor: const Color(0xFFF9F6FF),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFFFE5EC)),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: const BorderSide(color: Color(0xFFFF4B72)),
                  ),
                  prefixIcon: const Icon(
                    Icons.calendar_month_rounded,
                    color: Color(0xFFFF4B72),
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFF9F6FF),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFFE5EC)),
                ),
                child: Column(
                  children: [
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      title: const Text(
                        "Hora de Inicio",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF666666),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        startTime.format(context),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      trailing: const Icon(
                        Icons.access_time_filled_rounded,
                        color: Color(0xFFB983FF),
                      ),
                      onTap: () async {
                        final t = await showTimePicker(
                          context: context,
                          initialTime: startTime,
                        );
                        if (t != null) setDialogState(() => startTime = t);
                      },
                    ),
                    const Divider(height: 1, color: Color(0xFFFFE5EC)),
                    ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 4,
                      ),
                      title: const Text(
                        "Hora de Fin",
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF666666),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      subtitle: Text(
                        endTime.format(context),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                      ),
                      trailing: const Icon(
                        Icons.access_time_filled_rounded,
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
                  ],
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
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
                Navigator.pop(context);
                final startStr =
                    "${startTime.hour.toString().padLeft(2, '0')}:${startTime.minute.toString().padLeft(2, '0')}";
                final endStr =
                    "${endTime.hour.toString().padLeft(2, '0')}:${endTime.minute.toString().padLeft(2, '0')}";
                if (schedule == null) {
                  _createWeeklySchedule(selectedDay, startStr, endStr);
                } else {
                  _updateWeeklySchedule(
                    schedule.id!,
                    selectedDay,
                    startStr,
                    endStr,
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
                  horizontal: 20,
                  vertical: 12,
                ),
              ),
              child: const Text(
                "Guardar",
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        ),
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
          "Horarios Semanales",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF1A1A1A),
            fontSize: 22,
          ),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded, color: Color(0xFFFF4B72)),
            onPressed: _fetchAllSchedules,
          ),
          PopupMenuButton<String>(
            onSelected: (day) =>
                day == 'ALL' ? _fetchAllSchedules() : _getSchedulesByDay(day),
            style: IconButton.styleFrom(
              foregroundColor: const Color(0xFFFF4B72),
            ),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'ALL',
                child: Text(
                  "Ver Todos",
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              ..._daysOfWeek.map(
                (d) => PopupMenuItem(
                  value: d['en']!,
                  child: Text(
                    d['es']!,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                ),
              ),
            ],
            icon: const Icon(Icons.filter_list_rounded),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
          // Banner estilizado profesional
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            child: InkWell(
              onTap: () =>
                  Navigator.pushNamed(context, AppRouter.scheduleExceptions),
              borderRadius: BorderRadius.circular(20),
              child: Ink(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: const Color(0xFFFFE5EC),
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
                child: const Row(
                  children: [
                    Icon(
                      Icons.edit_calendar_rounded,
                      color: Color(0xFFFF2A6D),
                      size: 24,
                    ),
                    SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Gestionar Excepciones de Horarios",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            "Configura días festivos, descansos o bloqueos extra.",
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF666666),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Icon(
                      Icons.arrow_forward_ios_rounded,
                      size: 14,
                      color: Color(0xFF888888),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: _isLoading
                ? const Center(
                    child: SizedBox(
                      width: 30,
                      height: 30,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          Color(0xFFFF2A6D),
                        ),
                      ),
                    ),
                  )
                : _schedules.isEmpty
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
                            Icons.calendar_today_rounded,
                            size: 50,
                            color: Color(0xFFFF4B72),
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          "No hay horarios activos configurados",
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
                      top: 6,
                      bottom: 90,
                    ),
                    physics: const BouncingScrollPhysics(),
                    itemCount: _schedules.length,
                    itemBuilder: (context, index) {
                      final item = _schedules[index];
                      final String dayEs = _translateDayToEs(item.dayOfWeek);
                      final String timeRange =
                          "${item.startTime.substring(0, 5)} - ${item.endTime.substring(0, 5)}";

                      return Container(
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: const Color(0xFFFFE5EC),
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
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [Color(0xFFFF4B72), Color(0xFFB983FF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(
                                    0xFFFF4B72,
                                  ).withOpacity(0.2),
                                  blurRadius: 8,
                                  offset: const Offset(0, 3),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.access_time_rounded,
                              color: Colors.white,
                              size: 22,
                            ),
                          ),
                          title: Text(
                            dayEs,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: Color(0xFF1A1A1A),
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: Text(
                              "Rango regular: $timeRange",
                              style: const TextStyle(
                                color: Color(0xFF666666),
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: const Icon(
                                  Icons.edit_outlined,
                                  color: Color(0xFFB983FF),
                                  size: 22,
                                ),
                                onPressed: () =>
                                    _showScheduleDialog(schedule: item),
                                tooltip: "Editar",
                              ),
                              IconButton(
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: Color(0xFFFF4B72),
                                  size: 22,
                                ),
                                onPressed: () => _confirmDisableDialog(
                                  item.id!,
                                  dayEs,
                                  timeRange,
                                ),
                                tooltip: "Deshabilitar",
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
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
          onPressed: () => _showScheduleDialog(),
          backgroundColor: Colors.transparent,
          elevation: 0,
          highlightElevation: 0,
          child: const Icon(Icons.add_rounded, color: Colors.white, size: 28),
        ),
      ),
    );
  }
}
