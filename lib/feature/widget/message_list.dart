import 'dart:io';

import 'package:flutter/material.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/models/chat_message.dart';
import 'package:health_care_app/feature/widget/meal_card.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class MessageList extends StatelessWidget {
  final List<ChatMessage> messages;
  final bool isLoading;

  const MessageList({
    super.key,
    required this.messages,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final itemCount = messages.length + (isLoading ? 1 : 0);

    return ListView.separated(
      padding: const EdgeInsets.all(20),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 20),
      itemBuilder: (context, index) {
        if (index >= messages.length) {
          return const _MessageBubble(isUser: false, isLoading: true);
        }

        final message = messages[index];

        switch (message.type) {
          case MessageType.text:
            return _MessageBubble(
              message: message.message,
              isUser: message.isUser,
            );
          case MessageType.meal:
            return MealCard(
              imagePath: message.imagePath,
              name: message.mealAnalysis?.name,
              summary: message.mealAnalysis?.summary,
              calories: message.mealAnalysis?.calories,
              protein: message.mealAnalysis?.protein,
              carbs: message.mealAnalysis?.carbs,
              fat: message.mealAnalysis?.fat,
              healthScore: message.mealAnalysis?.healthScore,
            );
          case MessageType.image:
            return _ImageBubble(
              imagePath: message.imagePath ?? '',
              isUser: message.isUser,
            );
        }
      },
    );
  }
}

class _ImageBubble extends StatelessWidget {
  final String imagePath;
  final bool isUser;

  const _ImageBubble({required this.imagePath, required this.isUser});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: isUser
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.file(
            File(imagePath),
            width: 220,
            height: 180,
            fit: BoxFit.cover,
          ),
        ),
      ],
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String? message;
  final bool isUser;
  final bool isLoading;

  const _MessageBubble({
    this.message,
    required this.isUser,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: isUser
          ? MainAxisAlignment.end
          : MainAxisAlignment.start,
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 280),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
          decoration: BoxDecoration(
            color: isUser ? AppColors.primary : Colors.grey.shade100,
            borderRadius: BorderRadius.circular(20),
          ),
          child: isLoading
              ? LoadingAnimationWidget.staggeredDotsWave(
                  color: AppColors.primary,
                  size: 24,
                )
              : Text(
                  message ?? '',
                  style: TextStyle(
                    color: isUser ? AppColors.white : AppColors.primary,
                    fontSize: 16,
                  ),
                ),
        ),
      ],
    );
  }
}
