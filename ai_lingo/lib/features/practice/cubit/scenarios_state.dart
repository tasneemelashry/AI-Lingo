import 'package:ai_lingo/features/ai/models/scenario.dart';

abstract class ScenariosState {}

class ScenariosInitial extends ScenariosState {}

class ScenariosLoading extends ScenariosState {}

class ScenariosLoaded extends ScenariosState {
  final List<Scenario> scenarios;
  ScenariosLoaded(this.scenarios);
}

class ScenariosError extends ScenariosState {
  final String message;
  ScenariosError(this.message);
}
