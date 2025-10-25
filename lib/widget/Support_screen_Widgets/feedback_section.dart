import 'package:flutter/material.dart';
import '../../app_colors.dart';

class FeedbackSection extends StatelessWidget {
  final int selectedRating;
  final TextEditingController feedbackController;
  final Function(int) onRatingChanged;
  final VoidCallback onSubmitFeedback;

  const FeedbackSection({
    super.key,
    required this.selectedRating,
    required this.feedbackController,
    required this.onRatingChanged,
    required this.onSubmitFeedback,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.cardBackgroundWhite,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.cardBorder, width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGolden.withOpacity(0.1),
            blurRadius: 6,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rate Your Experience',
            style: TextStyle(
              color: AppColors.textPrimary,
              fontWeight: FontWeight.w600,
              fontSize: 18,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'How was your support experience?',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 16),
          RatingStars(
            selectedRating: selectedRating,
            onRatingChanged: onRatingChanged,
          ),
          const SizedBox(height: 16),
          FeedbackTextField(controller: feedbackController),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: onSubmitFeedback,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryGolden,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Submit Feedback',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RatingStars extends StatelessWidget {
  final int selectedRating;
  final Function(int) onRatingChanged;

  const RatingStars({
    super.key,
    required this.selectedRating,
    required this.onRatingChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: List.generate(5, (index) {
        return GestureDetector(
          onTap: () => onRatingChanged(index + 1),
          child: Icon(
            Icons.star,
            size: 32,
            color: selectedRating > index
                ? AppColors.primaryGolden
                : AppColors.textSecondary.withOpacity(0.3),
          ),
        );
      }),
    );
  }
}

class FeedbackTextField extends StatelessWidget {
  final TextEditingController controller;

  const FeedbackTextField({
    super.key,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      maxLines: 3,
      decoration: InputDecoration(
        hintText: 'Share your feedback...',
        hintStyle: const TextStyle(
          color: AppColors.textSecondary,
          fontSize: 14,
          fontFamily: 'Inter',
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryGolden),
        ),
        filled: true,
        fillColor: AppColors.bgPrimary,
      ),
    );
  }
}
