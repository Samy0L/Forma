import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/weekly_plan.dart';

/// Planul salvat al utilizatorului. Backend-ul și salvarea locală vin mai târziu.
abstract interface class PlanRepository {
  Future<WeeklyPlan?> load();
  Future<void> save(WeeklyPlan plan);
}

/// Ține planul doar în memorie, cât rulează aplicația.
class InMemoryPlanRepository implements PlanRepository {
  WeeklyPlan? _plan;

  @override
  Future<WeeklyPlan?> load() async => _plan;

  @override
  Future<void> save(WeeklyPlan plan) async => _plan = plan;
}

final planRepositoryProvider = Provider<PlanRepository>((ref) => InMemoryPlanRepository());
