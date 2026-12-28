import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/core/helper/app_motion.dart';
import 'package:health_care_app/core/helper/app_text.dart';
import 'package:health_care_app/feature/widget/meal_card.dart';
import 'package:health_care_app/models/chat_message.dart';
import 'package:loading_animation_widget/loading_animation_widget.dart';

class MessageList extends StatefulWidget {
  final List<ChatMessage> messages;
  final bool isLoading;
  final ScrollController scrollController;

  const MessageList({
    super.key,
    required this.messages,
    required this.scrollController,
    this.isLoading = false,
  });

  @override
  State<MessageList> createState() => _MessageListState();
}

class _MessageListState extends State<MessageList> {
  @override
  void didUpdateWidget(covariant MessageList oldWidget) {
    super.didUpdateWidget(oldWidget);
    final oldCount = oldWidget.messages.length;
    final newCount = widget.messages.length;
    final loadingAppeared = !oldWidget.isLoading && widget.isLoading;
    if (newCount == oldCount && !loadingAppeared) return;

    final ownMessageAdded = newCount > oldCount && widget.messages.last.isUser;
    final wasNearBottom =
        !oldWidget.scrollController.hasClients ||
        oldWidget.scrollController.position.maxScrollExtent -
                oldWidget.scrollController.position.pixels <=
            120;
    if (!ownMessageAdded && !wasNearBottom) return;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !widget.scrollController.hasClients) return;
      widget.scrollController.animateTo(
        widget.scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final messages = widget.messages;
    final isLoading = widget.isLoading;
    final itemCount = messages.length + (isLoading ? 1 : 0);

    if (itemCount == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsetsDirectional.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: const BoxDecoration(
                  color: AppColors.tertiary,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: AppColors.primary,
                  size: 30,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'startNutritionChat'.tr(),
                style: AppTextStyles.bodyLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'chatEmptyBody'.tr(),
                style: AppTextStyles.bodySmall,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.separated(
      controller: widget.scrollController,
      padding: const EdgeInsetsDirectional.all(20),
      itemCount: itemCount,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        if (index >= messages.length) {
          return const _MessageBubble(isUser: false, isLoading: true);
        }

        final message = messages[index];

        final Widget child;
        switch (message.type) {
          case MessageType.text:
            child = _MessageBubble(
              message:
                  message.message ==
                      'Hi there\nWhat would you like to eat today?'
                  ? 'chatWelcome'.tr()
                  : _localizedChatMessage(message.message),
              isUser: message.isUser,
            );
          case MessageType.meal:
            child = PressScale(
              child: MealCard(
                imagePath: message.imagePath,
                name: message.mealAnalysis?.name,
                summary: message.mealAnalysis?.summary,
                calories: message.mealAnalysis?.calories,
                protein: message.mealAnalysis?.protein,
                carbs: message.mealAnalysis?.carbs,
                fat: message.mealAnalysis?.fat,
                healthScore: message.mealAnalysis?.healthScore,
              ),
            );
          case MessageType.image:
            child = _ImageBubble(
              imagePath: message.imagePath ?? '',
              isUser: message.isUser,
            );
        }

        return StaggeredFadeRise(index: index, child: child);
      },
    );
  }

  String _localizedChatMessage(String value) => switch (value) {
    'Request rejected by Firebase App Check. Verify your App Check setup and debug token.' =>
      'chatAppCheckError'.tr(),
    'Gemini is busy right now. Please wait a moment and try again.' =>
      'chatBusyError'.tr(),
    'Connection to Gemini was interrupted. Check your internet connection and try again.' =>
      'chatNetworkError'.tr(),
    'Gemini model is not available for this Firebase project. Try another Gemini model or check your Firebase AI Logic setup.' =>
      'chatModelError'.tr(),
    'The nutrition assistant is unavailable. Please try again.' =>
      'chatGenericError'.tr(),
    _ => value,
  };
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
          borderRadius: BorderRadius.circular(20),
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
        Flexible(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 280),
            padding: const EdgeInsetsDirectional.symmetric(
              horizontal: 16,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: isUser ? AppColors.primary : AppColors.white,
              borderRadius: BorderRadiusDirectional.only(
                topStart: const Radius.circular(20),
                topEnd: const Radius.circular(20),
                bottomStart: Radius.circular(isUser ? 20 : 6),
                bottomEnd: Radius.circular(isUser ? 6 : 20),
              ),
              border: isUser ? null : Border.all(color: AppColors.border),
              boxShadow: isUser
                  ? null
                  : const [
                      BoxShadow(
                        color: AppColors.shadow,
                        blurRadius: 10,
                        offset: Offset(0, 3),
                      ),
                    ],
            ),
            child: isLoading
                ? LoadingAnimationWidget.staggeredDotsWave(
                    color: AppColors.primary,
                    size: 24,
                  )
                : Text(
                    message ?? '',
                    style: AppTextStyles.bodyMedium.copyWith(
                      color: isUser ? AppColors.white : AppColors.black,
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}
