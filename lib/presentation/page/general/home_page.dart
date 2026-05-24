import 'package:flutter/material.dart';
import 'package:nailuxe/data/services/auth_service.dart';
import 'package:nailuxe/routing/app_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with SingleTickerProviderStateMixin {
  String role = "";
  String userName = "";
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    loadSession();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOut),
    );

    _scaleAnimation = Tween<double>(begin: 0.92, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      role = prefs.getString("role") ?? "";
      userName = prefs.getString("fullName") ?? "Usuario";
    });
    _animationController.forward();
  }

  Future<void> logout() async {
    await AuthService().logout();

    if (!mounted) return;

    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRouter.login,
      (route) => false,
    );
  }

  String _getRoleLabel() {
    if (role == "ADMIN") return "Administrador";
    if (role == "CLIENTE" || role == "CLIENT") return "Cliente";
    return "Usuario";
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = role == "ADMIN";

    final List<_MenuItem> clientMenu = [
      _MenuItem("Servicios", Icons.spa, AppRouter.services, isCTA: false),
      _MenuItem(
        "Mis Reservas",
        Icons.calendar_month,
        AppRouter.myReservations,
        isCTA: false,
      ),
      _MenuItem(
        "Crear Reserva",
        Icons.add_circle,
        AppRouter.createReservation,
        isCTA: true,
      ),
      _MenuItem("Reseñas", Icons.star, AppRouter.reviews, isCTA: false),
      _MenuItem("Perfil", Icons.person, AppRouter.profile, isCTA: false),
      _MenuItem(
        "Disponibilidad",
        Icons.access_time,
        AppRouter.availability,
        isCTA: false,
      ),
    ];

    final List<_MenuItem> adminMenu = [
      _MenuItem(
        "Servicios Admin",
        Icons.build,
        AppRouter.adminServices,
        isCTA: false,
      ),
      _MenuItem(
        "Reservas Admin",
        Icons.admin_panel_settings,
        AppRouter.adminReservations,
        isCTA: false,
      ),
      _MenuItem(
        "Horarios",
        Icons.schedule,
        AppRouter.weeklySchedules,
        isCTA: false,
      ),
      _MenuItem(
        "Excepciones",
        Icons.block,
        AppRouter.scheduleExceptions,
        isCTA: false,
      ),
      _MenuItem("Dashboard", Icons.dashboard, AppRouter.dashboard, isCTA: true),
      _MenuItem("Reseñas", Icons.star, AppRouter.reviews, isCTA: false),
      _MenuItem("Usuarios", Icons.people, AppRouter.profile, isCTA: false),
    ];

    final menu = isAdmin ? adminMenu : clientMenu;

    return Scaffold(
      backgroundColor: const Color(
        0xFFF9F6FF,
      ), // Mismo fondo sutil de la Splash
      body: SafeArea(
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(scale: _scaleAnimation, child: child),
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Agenda Nails",
                          style: TextStyle(
                            color: Color(0xFF1A1A1A),
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          "Luxury Booking System",
                          style: TextStyle(
                            color: const Color(0xFF1A1A1A).withOpacity(0.6),
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.5,
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      onPressed: logout,
                      icon: const Icon(
                        Icons.logout_rounded,
                        color: Color(0xFF1A1A1A),
                      ),
                      tooltip: "Cerrar sesión",
                      style: IconButton.styleFrom(
                        backgroundColor: const Color(
                          0xFFFFE5EC,
                        ), // Más acorde a la paleta rosa
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: const Color(0xFFFFB6C1),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFFFF4B72).withOpacity(0.12),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: const Color(0xFFFF4B72), // Color de la splash
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFFF4B72).withOpacity(0.3),
                              blurRadius: 15,
                              spreadRadius: 1,
                            ),
                          ],
                        ),
                        child: const Icon(
                          Icons.person_outline_rounded,
                          color: Colors.white,
                          size: 26,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _getRoleLabel().toUpperCase(),
                              style: const TextStyle(
                                color: Color(0xFFFF4B72),
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              userName,
                              style: const TextStyle(
                                color: Color(0xFF1A1A1A),
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Expanded(
                  child: GridView.builder(
                    itemCount: menu.length,
                    physics: const BouncingScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          childAspectRatio: 1.05,
                        ),
                    itemBuilder: (context, index) {
                      final item = menu[index];

                      return GestureDetector(
                        onTap: () {
                          Navigator.pushNamed(context, item.route);
                        },
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(22),
                            gradient: item.isCTA
                                ? const LinearGradient(
                                    colors: [
                                      Color(
                                        0xFFFF4B72,
                                      ), // Mismo degradado Splash
                                      Color(0xFFB983FF),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  )
                                : const LinearGradient(
                                    colors: [
                                      Color(0xFFFDFBFF), // Fondo claro premium
                                      Colors.white,
                                    ],
                                  ),
                            border: item.isCTA
                                ? null
                                : Border.all(
                                    color: const Color(0xFFFFE5EC),
                                    width: 1.5,
                                  ),
                            boxShadow: [
                              BoxShadow(
                                color: item.isCTA
                                    ? const Color(0xFFFF4B72).withOpacity(0.25)
                                    : const Color(0xFF1A1A1A).withOpacity(0.05),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(18),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: item.isCTA
                                            ? Colors.white.withOpacity(0.22)
                                            : const Color(0xFFFFE5EC),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        item.icon,
                                        color: item.isCTA
                                            ? Colors.white
                                            : const Color(0xFFFF4B72),
                                        size: 26,
                                      ),
                                    ),
                                    Icon(
                                      Icons.arrow_forward_ios_rounded,
                                      color: item.isCTA
                                          ? Colors.white70
                                          : const Color(
                                              0xFF1A1A1A,
                                            ).withOpacity(0.35),
                                      size: 13,
                                    ),
                                  ],
                                ),
                                Text(
                                  item.title,
                                  style: TextStyle(
                                    color: item.isCTA
                                        ? Colors.white
                                        : const Color(0xFF1A1A1A),
                                    fontSize: 15,
                                    fontWeight: FontWeight
                                        .w800, // Mayor grosor para legibilidad extrema
                                    letterSpacing: 0.3,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MenuItem {
  final String title;
  final IconData icon;
  final String route;
  final bool isCTA;

  _MenuItem(this.title, this.icon, this.route, {required this.isCTA});
}
