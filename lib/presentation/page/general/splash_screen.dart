import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:jwt_decoder/jwt_decoder.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersive);

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));

    _scaleAnimation = Tween<double>(
      begin: 0.85,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutBack));

    _controller.forward();

    checkSession();
  }

  Future<void> checkSession() async {
    await Future.delayed(const Duration(seconds: 3));

    final prefs = await SharedPreferences.getInstance();

    final token = prefs.getString("accessToken");

    if (!mounted) return;

    // NO EXISTE TOKEN
    if (token == null || token.isEmpty) {
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    // TOKEN EXPIRADO
    if (JwtDecoder.isExpired(token)) {
      await prefs.clear();

      Navigator.pushReplacementNamed(context, '/login');
      return;
    }

    // SESIÓN VÁLIDA
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  void dispose() {
    _controller.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(
        0xFFF9F6FF,
      ), // Fondo sutil lila/blanco para contraste
      body: SizedBox(
        width: double.infinity,
        height: double.infinity,
        child: Center(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(
              scale: _scaleAnimation,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // ICONO / LOGO con tonos pasteles vibrantes y sombra de contraste
                  Container(
                    padding: const EdgeInsets.all(22),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [
                          Color(0xFFFF4B72), // Rosa pastel más intenso y vivo
                          Color(0xFFB983FF), // Lila pastel definido
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFF4B72).withOpacity(0.4),
                          blurRadius: 25,
                          spreadRadius: 1,
                          offset: const Offset(0, 8),
                        ),
                      ],
                    ),
                    child: const Icon(Icons.spa, size: 55, color: Colors.white),
                  ),

                  const SizedBox(height: 30),

                  // TITULO en Gris Oscuro de alta legibilidad
                  const Text(
                    "Agenda Nails",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Color(
                        0xFF1A1A1A,
                      ), // Mayor contraste contra el fondo claro
                      letterSpacing: 1.2,
                    ),
                  ),

                  const SizedBox(height: 8),

                  // SUBTITULO
                  const Text(
                    "Luxury Booking System",
                    style: TextStyle(
                      fontSize: 14,
                      color: Color(0xFF666666), // Gris más oscuro y legible
                      fontWeight: FontWeight.w500,
                      letterSpacing: 2,
                    ),
                  ),

                  const SizedBox(height: 40),

                  // LOADING con acento Magenta/Coral Vibrante (CTA)
                  const SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Color(0xFFFF2A6D), // Magenta vibrante
                      ),
                    ),
                  ),

                  const SizedBox(height: 20),

                  // TEXTO DE CARGA
                  const Text(
                    "Cargando experiencia...",
                    style: TextStyle(
                      color: Color(
                        0xFF888888,
                      ), // Ajuste de contraste para el texto pequeño
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
