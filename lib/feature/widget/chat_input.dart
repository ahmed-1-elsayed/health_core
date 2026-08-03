import 'package:flutter/material.dart';
import 'package:health_care_app/core/helper/app_colors.dart';

class ChatInput extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final VoidCallback onPickImage;

  const ChatInput({
    super.key,
    required this.controller,
    required this.onSend,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
        color: AppColors.white,
        child: Container(
          height: 56,
          decoration: BoxDecoration(
            color: AppColors.chatinput,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onPickImage,
                icon: const Icon(
                  Icons.camera_alt_outlined,
                  color: AppColors.primary,
                ),
              ),

              Expanded(
                child: TextField(
                  controller: controller,
                  onSubmitted: (_) => onSend(),
                  decoration: const InputDecoration(
                    hintText: "Ask anything about your diet...",
                    border: InputBorder.none,
                    isCollapsed: true,
                  ),
                ),
              ),

              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: InkWell(
                  onTap: onSend,
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 38,
                    height: 38,
                    decoration: const BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
