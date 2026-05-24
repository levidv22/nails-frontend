import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nailuxe/data/models/user_model.dart';
import 'package:nailuxe/data/services/auth_service.dart';
import 'package:nailuxe/routing/app_router.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final AuthService _authService = AuthService();
  bool loading = false;
  bool _obscurePassword = true;

  Future<void> register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => loading = true);

    // Adjuntamos el prefijo +51 de forma lógica para el backend
    final fullPhoneNumber = "+51${phoneController.text.trim()}";

    final user = UserModel(
      fullName: nameController.text.trim(),
      phone: fullPhoneNumber,
      email: emailController.text.trim(),
      password: passwordController.text,
      role: "CLIENT",
    );

    try {
      await _authService.register(user);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("¡Cuenta creada con éxito! Inicia sesión."),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );

      Navigator.pushReplacementNamed(context, AppRouter.login);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("No se pudo crear el usuario: ${e.toString()}"),
          backgroundColor: const Color(0xFFFF4B72),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF9F6FF),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 20),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Text(
                    "Crear Cuenta",
                    style: TextStyle(
                      color: Color(0xFF1A1A1A),
                      fontSize: 28,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Regístrate para agendar tus citas premium",
                    style: TextStyle(
                      color: const Color(0xFF1A1A1A).withOpacity(0.5),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 35),

                  // Nombre (Solo letras)
                  TextFormField(
                    controller: nameController,
                    keyboardType: TextInputType.name,
                    style: const TextStyle(color: Color(0xFF1A1A1A)),
                    inputFormatters: [
                      FilteringTextInputFormatter.allow(
                        RegExp(r'[a-zA-ZáéíóúÁÉÍÓÚñÑ\s]'),
                      ),
                    ],
                    decoration: _inputStyle(
                      "Nombre Completo",
                      Icons.person_outline_rounded,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "El nombre es requerido";
                      }
                      if (value.trim().length < 3) {
                        return "Ingresa un nombre válido";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  // Teléfono (Solo 9 números y +51 por defecto)
                  TextFormField(
                    controller: phoneController,
                    keyboardType: TextInputType.phone,
                    style: const TextStyle(color: Color(0xFF1A1A1A)),
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(9),
                    ],
                    decoration: _inputStyle(
                      "Teléfono",
                      Icons.phone_android_rounded,
                      prefixText: "+51 ",
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "El teléfono es requerido";
                      }
                      if (value.length != 9) {
                        return "El teléfono debe tener exactamente 9 dígitos";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  // Correo
                  TextFormField(
                    controller: emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Color(0xFF1A1A1A)),
                    decoration: _inputStyle(
                      "Correo Electrónico",
                      Icons.mail_outline_rounded,
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return "El correo es requerido";
                      }
                      final emailRegex = RegExp(
                        r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                      );
                      if (!emailRegex.hasMatch(value.trim())) {
                        return "Ingresa un correo electrónico válido";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  // Contraseña Fuerte
                  TextFormField(
                    controller: passwordController,
                    obscureText: _obscurePassword,
                    style: const TextStyle(color: Color(0xFF1A1A1A)),
                    decoration: _inputStyle(
                      "Contraseña",
                      Icons.lock_outline_rounded,
                      suffix: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off_rounded
                              : Icons.visibility_rounded,
                          color: const Color(0xFF1A1A1A).withOpacity(0.4),
                        ),
                        onPressed: () => setState(
                          () => _obscurePassword = !_obscurePassword,
                        ),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return "La contraseña es requerida";
                      }
                      if (value.length < 8) {
                        return "Debe tener como mínimo 8 caracteres";
                      }
                      // Validar mayúscula, minúscula, número y símbolo
                      final strongPasswordRegex = RegExp(
                        r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&._-]).{8,}$',
                      );
                      if (!strongPasswordRegex.hasMatch(value)) {
                        return "Debe incluir mayúscula, minúscula, número y símbolo";
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 35),

                  // Botón Registrarse
                  SizedBox(
                    width: double.infinity,
                    height: 55,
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
                      child: ElevatedButton(
                        onPressed: loading ? null : register,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: loading
                            ? const SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2.5,
                                ),
                              )
                            : const Text(
                                "Registrarse",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // Redirección a Login
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "¿Ya tienes una cuenta? ",
                        style: TextStyle(
                          color: const Color(0xFF1A1A1A).withOpacity(0.6),
                        ),
                      ),
                      GestureDetector(
                        onTap: () =>
                            Navigator.pushNamed(context, AppRouter.login),
                        child: const Text(
                          "Iniciar Sesión",
                          style: TextStyle(
                            color: Color(0xFFFF4B72),
                            fontWeight: FontWeight.bold,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _inputStyle(
    String label,
    IconData icon, {
    Widget? suffix,
    String? prefixText,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: const Color(0xFF1A1A1A).withOpacity(0.5),
        fontSize: 14,
      ),
      prefixIcon: Icon(
        icon,
        color: const Color(0xFFFF4B72).withOpacity(0.7),
        size: 22,
      ),
      prefixText: prefixText,
      prefixStyle: const TextStyle(
        color: Color(0xFF1A1A1A),
        fontWeight: FontWeight.bold,
        fontSize: 15,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
      errorStyle: const TextStyle(fontWeight: FontWeight.w600),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFFFE5EC), width: 1.5),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Color(0xFFFF4B72), width: 1.8),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.5),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: const BorderSide(color: Colors.redAccent, width: 1.8),
      ),
    );
  }
}
