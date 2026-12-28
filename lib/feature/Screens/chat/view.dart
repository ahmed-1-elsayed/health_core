import 'dart:io';
import 'package:easy_localization/easy_localization.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:health_care_app/core/helper/app_colors.dart';
import 'package:health_care_app/feature/Screens/chat/cubit/chat_cubit.dart';
import 'package:health_care_app/feature/Screens/chat/cubit/chat_state.dart';
import 'package:health_care_app/feature/widget/chat_input.dart';
import 'package:health_care_app/feature/widget/header.dart';
import 'package:health_care_app/feature/widget/message_list.dart';
import 'package:image_picker/image_picker.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController controller = TextEditingController();
  final ScrollController messageScrollController = ScrollController();
  final ImagePicker imagePicker = ImagePicker();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.read<ChatCubit>().setResponseLanguage(context.locale.languageCode);
  }

  @override
  void dispose() {
    controller.dispose();
    messageScrollController.dispose();
    super.dispose();
  }

  void sendMessage() {
    context.read<ChatCubit>().sendMessage(controller.text);
    controller.clear();
  }

  Future<void> pickFoodImage() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt_outlined),
                title: Text('camera'.tr()),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: Text('gallery'.tr()),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );

    if (source == null || !mounted) return;

    final image = await imagePicker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1200,
    );

    if (image == null || !mounted) return;

    await context.read<ChatCubit>().analyzeFoodImage(File(image.path));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      // The chat input applies the keyboard inset itself so the header and
      // message list container are not resized by the Scaffold every frame.
      resizeToAvoidBottomInset: false,
      body: SafeArea(
        child: Column(
          children: [
            const Header(),
            Expanded(
              child: BlocBuilder<ChatCubit, ChatState>(
                builder: (context, state) {
                  return MessageList(
                    messages: state.messages,
                    isLoading: state.isLoading,
                    scrollController: messageScrollController,
                  );
                },
              ),
            ),
            ChatInput(
              controller: controller,
              onSend: sendMessage,
              onPickImage: pickFoodImage,
            ),
          ],
        ),
      ),
    );
  }
}
