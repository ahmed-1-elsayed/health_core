import 'package:equatable/equatable.dart';
import 'package:health_care_app/models/home_model.dart';

class HomeState extends Equatable {
  final HomeData data;

  const HomeState({
    this.data = const HomeData(calories: 0, protein: 0, carbs: 0, fat: 0),
  });

  HomeState copyWith({HomeData? data}) {
    return HomeState(data: data ?? this.data);
  }

  @override
  List<Object> get props => [data];
}
