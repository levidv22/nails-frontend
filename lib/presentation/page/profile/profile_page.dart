import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/data/models/user_model.dart';
import 'package:nailuxe/data/services/auth_service.dart';
import 'package:nailuxe/data/services/user_service.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final UserService _userService = UserService();
  final AuthService _authService = AuthService();
  final String baseUrl = ApiConstants.baseUrl;
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _fullNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  UserModel? user;
  File? selectedImage;

  bool loading = true;
  bool updating = false;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  Future<void> loadProfile() async {
    setState(() {
      loading = true;
    });

    try {
      final userId = await _authService.getUserId();

      if (userId == null) {
        throw Exception("Usuario no autenticado");
      }

      final response = await _userService.getProfile(userId);

      setState(() {
        user = response;
        _fullNameController.text = response.fullName;
        _phoneController.text = response.phone;
        _emailController.text = response.email;
      });
    } catch (e) {
      showError(e.toString());
    }

    setState(() {
      loading = false;
    });
  }

  Future<void> pickImage() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (picked != null) {
        setState(() {
          selectedImage = File(picked.path);
        });
      }
    } catch (e) {
      showError("Error seleccionando imagen");
    }
  }

  Future<void> updateProfile() async {
    if (!_formKey.currentState!.validate()) return;
    if (user == null) return;

    setState(() {
      updating = true;
    });

    try {
      String cleanImagePath = user!.profileImage ?? '';
      if (cleanImagePath.contains('uploads/')) {
        cleanImagePath = cleanImagePath.substring(
          cleanImagePath.indexOf('uploads/'),
        );
      }

      final updatedUser = UserModel(
        id: user!.id,
        fullName: _fullNameController.text.trim(),
        phone: _phoneController.text.trim(),
        email: _emailController.text.trim(),
        password: user!.password,
        profileImage: cleanImagePath,
        role: user!.role,
        active: user!.active,
        createdAt: user!.createdAt,
      );

      final response = await _userService.updateProfile(
        userId: user!.id!,
        user: updatedUser,
        image: selectedImage,
      );

      setState(() {
        user = response;
        selectedImage = null;
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          content: Text(
            "Perfil actualizado correctamente",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      showError(e.toString());
    }

    setState(() {
      updating = false;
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

  String _formatDisplayDate(String? rawDate) {
    if (rawDate == null || rawDate.isEmpty) return '-';
    try {
      final parsedDate = DateTime.parse(rawDate);
      return DateFormat("dd/MM/yyyy").format(parsedDate);
    } catch (_) {
      return rawDate;
    }
  }

  Widget buildProfileImage() {
    if (selectedImage != null) {
      return CircleAvatar(
        radius: 58,
        backgroundColor: Colors.white,
        backgroundImage: FileImage(selectedImage!),
      );
    }

    if (user?.profileImage != null && user!.profileImage!.isNotEmpty) {
      final String imagePath = user!.profileImage!;
      final String imageUrl = imagePath.startsWith('http')
          ? imagePath
          : "${ApiConstants.baseUrl}/$imagePath";

      return CircleAvatar(
        radius: 58,
        backgroundColor: Colors.white,
        backgroundImage: NetworkImage(imageUrl),
      );
    }

    return const CircleAvatar(
      radius: 58,
      backgroundColor: Color(0xFFF0E6FF),
      child: Icon(
        Icons.person_outline_rounded,
        size: 55,
        color: Color(0xFFFF4B72),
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
          "Mi Perfil",
          style: TextStyle(
            color: Color(0xFF1A1A1A),
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
        centerTitle: false,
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
          : user == null
          ? const Center(
              child: Text(
                "No se pudo cargar el perfil",
                style: TextStyle(
                  color: Color(0xFF1A1A1A),
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // SECCIÓN AVATAR PREMIUM
                    Center(
                      child: Stack(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [Color(0xFFFF4B72), Color(0xFFB983FF)],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                            ),
                            child: buildProfileImage(),
                          ),
                          Positioned(
                            bottom: 2,
                            right: 2,
                            child: InkWell(
                              onTap: pickImage,
                              borderRadius: BorderRadius.circular(100),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFFFF2A6D),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFFFF2A6D,
                                      ).withOpacity(0.3),
                                      blurRadius: 8,
                                      offset: const Offset(0, 3),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.camera_alt_rounded,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // CARD DE INFORMACIÓN DE CUENTA DE SISTEMA
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: const Color(0xFFFFE5EC),
                          width: 1.2,
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: const Color(0xFF1A1A1A).withOpacity(0.02),
                            blurRadius: 12,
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
                                user!.role.toUpperCase(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 15,
                                  color: Color(0xFFB983FF),
                                  letterSpacing: 0.5,
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: user!.active == true
                                      ? const Color(0xFFE8F5E9)
                                      : const Color(0xFFFFE5EC),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(
                                  user!.active == true ? "Activo" : "Inactivo",
                                  style: TextStyle(
                                    color: user!.active == true
                                        ? Colors.green.shade700
                                        : const Color(0xFFFF4B72),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const Divider(height: 24, color: Color(0xFFFFE5EC)),
                          Row(
                            children: [
                              const Icon(
                                Icons.info_outline_rounded,
                                color: Colors.grey,
                                size: 16,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                "Miembro desde: ${_formatDisplayDate(user!.createdAt)}",
                                style: const TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 30),

                    // CAMPOS EDITABLES DE FORMULARIO
                    _buildSectionLabel("Datos Personales"),
                    const SizedBox(height: 12),

                    // Nombre Completo
                    TextFormField(
                      controller: _fullNameController,
                      style: const TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: _inputStyle(
                        "Nombre Completo",
                        Icons.person_outline_rounded,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "El nombre completo es requerido";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Teléfono (Límite estricto a 9 dígitos y solo números)
                    TextFormField(
                      controller: _phoneController,
                      keyboardType: TextInputType.phone,
                      style: const TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontWeight: FontWeight.w600,
                      ),
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                        LengthLimitingTextInputFormatter(9),
                      ],
                      decoration: _inputStyle(
                        "Teléfono Móvil",
                        Icons.phone_android_rounded,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "El número de teléfono es requerido";
                        }
                        if (value.trim().length != 9) {
                          return "El teléfono debe contener exactamente 9 dígitos";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),

                    // Correo Electrónico
                    TextFormField(
                      controller: _emailController,
                      keyboardType: TextInputType.emailAddress,
                      style: const TextStyle(
                        color: Color(0xFF1A1A1A),
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: _inputStyle(
                        "Correo Electrónico",
                        Icons.mail_outline_rounded,
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return "El correo electrónico es requerido";
                        }
                        final emailRegex = RegExp(
                          r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$',
                        );
                        if (!emailRegex.hasMatch(value.trim())) {
                          return "Por favor ingresa un formato de correo válido";
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 40),

                    // BOTÓN ACCIÓN GUARDAR (CTA Gradiente de Marca)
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
                          onPressed: updating ? null : updateProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.transparent,
                            shadowColor: Colors.transparent,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          icon: updating
                              ? const SizedBox.shrink()
                              : const Icon(
                                  Icons.save_alt_rounded,
                                  color: Colors.white,
                                ),
                          label: updating
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  "Guardar Cambios",
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF1A1A1A),
        fontSize: 15,
        fontWeight: FontWeight.bold,
        letterSpacing: 0.3,
      ),
    );
  }

  InputDecoration _inputStyle(String label, IconData icon) {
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
