import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:nailuxe/core/constants/api_constants.dart';
import 'package:nailuxe/data/models/review_model.dart';
import 'package:nailuxe/data/services/review_service.dart';
import 'package:nailuxe/routing/app_router.dart';

class ReviewsPage extends StatefulWidget {
  const ReviewsPage({super.key});

  @override
  State<ReviewsPage> createState() => _ReviewsPageState();
}

class _ReviewsPageState extends State<ReviewsPage> {
  final ReviewService _reviewService = ReviewService();
  List<ReviewModel> reviews = [];
  bool loading = true;

  // Paleta de colores Luxury basada en tu identidad Nailuxe
  final Color brandPink = const Color(0xFFFF4B72);
  final Color brandPurple = const Color(0xFFB983FF);
  final Color brandMagenta = const Color(0xFFFF2A6D);
  final Color backgroundColor = const Color(0xFFF9F6FF);
  final Color darkText = const Color(0xFF1A1A1A);
  final Color mutedText = const Color(0xFF666666);

  @override
  void initState() {
    super.initState();
    loadReviews();
  }

  Future<void> loadReviews() async {
    setState(() {
      loading = true;
    });

    try {
      final response = await _reviewService.getPublicReviews();
      setState(() {
        reviews = response;
      });
    } catch (e) {
      showError(e.toString());
    }

    setState(() {
      loading = false;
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

  Widget buildStars(int rating) {
    return Row(
      children: List.generate(
        5,
        (index) => Icon(
          index < rating ? Icons.star_rounded : Icons.star_border_rounded,
          color: const Color(0xFFFFB800),
          size: 20,
        ),
      ),
    );
  }

  Widget buildReviewCard(ReviewModel review) {
    final imageUrl = review.imageUrl != null && review.imageUrl!.isNotEmpty
        ? "${ApiConstants.baseUrl}/${review.imageUrl}"
        : null;

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFFFE5EC), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: darkText.withOpacity(0.02),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (imageUrl != null)
            ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(22),
              ),
              child: Image.network(
                imageUrl,
                width: double.infinity,
                height: 240,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) {
                  return Container(
                    height: 120,
                    color: backgroundColor,
                    child: Center(
                      child: Icon(
                        Icons.image_not_supported_outlined,
                        size: 36,
                        color: brandPurple.withOpacity(0.5),
                      ),
                    ),
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [brandPink, brandPurple],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: brandPink.withOpacity(0.2),
                            blurRadius: 8,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      child: Center(
                        child: Text(
                          review.client?.fullName
                                  .substring(0, 1)
                                  .toUpperCase() ??
                              "?",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            review.client?.fullName ?? "Cliente Nailuxe",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: darkText,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            review.createdAt != null
                                ? DateFormat(
                                    "dd/MM/yyyy • HH:mm",
                                  ).format(DateTime.parse(review.createdAt!))
                                : "-",
                            style: TextStyle(
                              color: mutedText,
                              fontSize: 12,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                buildStars(review.rating),
                const SizedBox(height: 12),
                Text(
                  review.comment,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.5,
                    color: darkText,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                if (review.reservation?.servi != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: brandPink.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: brandPink.withOpacity(0.15),
                        width: 1,
                      ),
                    ),
                    child: Text(
                      review.reservation!.servi!.name,
                      style: TextStyle(
                        color: brandMagenta,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmpty() {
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
                Icons.rate_review_outlined,
                size: 60,
                color: brandPink,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              "Todavía no existen reseñas",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: darkText,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Sé el primero en compartir tu experiencia con nosotros.",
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
          "Reseñas",
          style: TextStyle(
            color: darkText,
            fontWeight: FontWeight.bold,
            fontSize: 22,
            letterSpacing: 0.5,
          ),
        ),
        centerTitle: false,
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          await Navigator.pushNamed(context, AppRouter.createReview);
          loadReviews();
        },
        elevation: 4,
        backgroundColor: brandMagenta,
        icon: const Icon(Icons.add_rounded, color: Colors.white),
        label: const Text(
          "Crear Reseña",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            letterSpacing: 0.5,
          ),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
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
          : reviews.isEmpty
          ? buildEmpty()
          : RefreshIndicator(
              onRefresh: loadReviews,
              color: brandMagenta,
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 20,
                ),
                physics: const BouncingScrollPhysics(),
                itemCount: reviews.length,
                itemBuilder: (_, index) {
                  return buildReviewCard(reviews[index]);
                },
              ),
            ),
    );
  }
}
