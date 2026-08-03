import 'package:equatable/equatable.dart';
import 'package:health_care_app/models/meal_analysis.dart';

enum MessageType { text, meal, image }

class ChatMessage extends Equatable {
  final MessageType type;
  final bool isUser;
  final String message;
  final String? imagePath;
  final MealAnalysis? mealAnalysis;

  const ChatMessage({
    required this.type,
    required this.isUser,
    this.message = '',
    this.imagePath,
    this.mealAnalysis,
  });

  @override
  List<Object?> get props => [type, isUser, message, imagePath, mealAnalysis];
}
