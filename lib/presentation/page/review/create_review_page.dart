import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nailuxe/data/models/reservation_model.dart';
import 'package:nailuxe/data/models/review_model.dart';
import 'package:nailuxe/data/models/user_model.dart';
import 'package:nailuxe/data/services/auth_service.dart';
import 'package:nailuxe/data/services/reservation_service.dart';
import 'package:nailuxe/data/services/review_service.dart';

class CreateReviewPage extends StatefulWidget {
  const CreateReviewPage({super.key});

  @override
  State<CreateReviewPage> createState() => _CreateReviewPageState();
}

class _CreateReviewPageState extends State<CreateReviewPage> {
  final ReviewService _reviewService = ReviewService();
  final ReservationService _reservationService = ReservationService();
  final AuthService _authService = AuthService();

  final TextEditingController _commentController = TextEditingController();

  List<ReservationModel> reservations = [];
  ReservationModel? selectedReservation;
  File? selectedImage;

  bool loading = true;
  bool creating = false;
  int rating = 5;

  // Paleta de colores Luxury basada en la identidad Nailuxe
  final Color brandPink = const Color(0xFFFF4B72);
  final Color brandPurple = const Color(0xFFB983FF);
  final Color brandMagenta = const Color(0xFFFF2A6D);
  final Color backgroundColor = const Color(0xFFF9F6FF);
  final Color darkText = const Color(0xFF1A1A1A);
  final Color mutedText = const Color(0xFF666666);

  @override
  void initState() {
    super.initState();
    loadReservations();
  }

  Future<void> loadReservations() async {
    setState(() {
      loading = true;
    });

    try {
      final userId = await _authService.getUserId();

      if (userId == null) {
        throw Exception("Usuario no autenticado");
      }

      final response = await _reservationService.getByClient(userId);
      final completedReservations = <ReservationModel>[];

      for (final reservation in response) {
        if (reservation.status == "COMPLETED") {
          final canReview = await _reviewService.canReview(reservation.id!);
          if (canReview) {
            completedReservations.add(reservation);
          }
        }
      }

      setState(() {
        reservations = completedReservations;
        if (reservations.isNotEmpty) {
          selectedReservation = reservations.first;
        }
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

  Future<void> createReview() async {
    if (selectedReservation == null) {
      showError("Seleccione una reserva");
      return;
    }

    if (_commentController.text.trim().isEmpty) {
      showError("Ingrese un comentario");
      return;
    }

    setState(() {
      creating = true;
    });

    try {
      String? imagePath;

      if (selectedImage != null) {
        imagePath = await _reviewService.uploadImage(selectedImage!.path);
      }

      final userId = await _authService.getUserId();

      final review = ReviewModel(
        rating: rating,
        comment: _commentController.text.trim(),
        imageUrl: imagePath,
        reservation: selectedReservation,
        client: UserModel(
          id: userId,
          fullName: "",
          phone: "",
          email: "",
          role: "CLIENT",
        ),
      );

      await _reviewService.createReview(review);

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          content: Text(
            "Reseña creada correctamente",
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      showError(e.toString());
    }

    setState(() {
      creating = false;
    });
  }

  void showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: brandPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(
          message,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  Widget buildStarsSelector() {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFE5EC), width: 1.2),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(5, (index) {
          final star = index + 1;
          return IconButton(
            onPressed: () {
              setState(() {
                rating = star;
              });
            },
            icon: Icon(
              star <= rating ? Icons.star_rounded : Icons.star_border_rounded,
              color: const Color(0xFFFFB800),
              size: 42,
            ),
          );
        }),
      ),
    );
  }

  Widget buildSelectedImage() {
    if (selectedImage == null) {
      return InkWell(
        onTap: pickImage,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          width: double.infinity,
          height: 180,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: const Color(0xFFFFE5EC), width: 1.2),
            boxShadow: [
              BoxShadow(
                color: darkText.withOpacity(0.01),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: brandPink.withOpacity(0.08),
                ),
                child: Icon(
                  Icons.add_a_photo_outlined,
                  size: 32,
                  color: brandPink,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Compartir foto de tu diseño",
                style: TextStyle(
                  color: darkText,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Inspira a otras personas (Opcional)",
                style: TextStyle(
                  color: mutedText,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: darkText.withOpacity(0.08),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.file(
              selectedImage!,
              width: double.infinity,
              height: 250,
              fit: BoxFit.cover,
            ),
          ),
        ),
        Positioned(
          top: 12,
          right: 12,
          child: InkWell(
            onTap: () {
              setState(() {
                selectedImage = null;
              });
            },
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: darkText.withOpacity(0.8),
              ),
              child: const Icon(
                Icons.close_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget buildEmptyReservations() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: brandPink.withOpacity(0.1),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                Icons.event_busy_outlined,
                size: 60,
                color: brandPink,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "No tienes reservas completadas",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Debes tener al menos una cita finalizada y sin reseñar para poder dejar tu opinión.",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: mutedText,
                fontSize: 14,
                fontWeight: FontWeight.w500,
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
      backgroundColor: backgroundColor,
      appBar: AppBar(
        systemOverlayStyle: const SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: Brightness.dark,
          statusBarBrightness: Brightness.light,
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: darkText, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "Crear Reseña",
          style: TextStyle(
            color: darkText,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: false,
      ),
      body: loading
          ? Center(
              child: SizedBox(
                width: 26,
                height: 26,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  valueColor: AlwaysStoppedAnimation<Color>(brandMagenta),
                ),
              ),
            )
          : reservations.isEmpty
          ? buildEmptyReservations()
          : SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Selecciona tu Servicio",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<ReservationModel>(
                    value: selectedReservation,
                    icon: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: brandPurple,
                      size: 26,
                    ),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: const BorderSide(
                          color: Color(0xFFFFE5EC),
                          width: 1.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide(color: brandPurple, width: 1.5),
                      ),
                    ),
                    items: reservations.map((reservation) {
                      return DropdownMenuItem(
                        value: reservation,
                        child: Text(
                          "${reservation.servi?.name ?? 'Servicio'} — ${reservation.reservationDate}",
                          style: TextStyle(
                            color: darkText,
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                      );
                    }).toList(),
                    onChanged: (value) {
                      setState(() {
                        selectedReservation = value;
                      });
                    },
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Column(
                      children: [
                        Text(
                          "¿Qué tal fue tu experiencia?",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                            color: darkText,
                          ),
                        ),
                        const SizedBox(height: 14),
                        buildStarsSelector(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    "Tu Comentario",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _commentController,
                    maxLines: 4,
                    style: TextStyle(
                      color: darkText,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          "Escribe aquí tu opinión sobre el servicio recibido...",
                      hintStyle: TextStyle(
                        color: mutedText.withOpacity(0.6),
                        fontSize: 14,
                        fontWeight: FontWeight.normal,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.all(18),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: const BorderSide(
                          color: Color(0xFFFFE5EC),
                          width: 1.2,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide(color: brandPurple, width: 1.5),
                      ),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    "Foto del Resultado",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                      color: darkText,
                    ),
                  ),
                  const SizedBox(height: 12),
                  buildSelectedImage(),
                  const SizedBox(height: 40),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(30),
                        gradient: creating
                            ? null
                            : LinearGradient(
                                colors: [brandPink, brandPurple],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                        boxShadow: [
                          if (!creating)
                            BoxShadow(
                              color: brandPink.withOpacity(0.3),
                              blurRadius: 16,
                              offset: const Offset(0, 6),
                            ),
                        ],
                      ),
                      child: ElevatedButton.icon(
                        onPressed: creating ? null : createReview,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: creating
                              ? Colors.grey.shade300
                              : Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                        icon: creating
                            ? SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2.5,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    brandMagenta,
                                  ),
                                ),
                              )
                            : const Icon(
                                Icons.send_rounded,
                                color: Colors.white,
                                size: 18,
                              ),
                        label: Text(
                          creating ? "Publicando..." : "Publicar Reseña",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: creating ? mutedText : Colors.white,
                            fontSize: 16,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            ),
    );
  }
}
