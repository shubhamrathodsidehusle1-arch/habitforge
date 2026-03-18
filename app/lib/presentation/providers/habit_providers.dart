import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/habit_model.dart';
import '../data/services/api_service.dart';

// API Service Provider
final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

// Auth State Provider
final authStateProvider = StreamProvider((ref) {
  final api = ref.watch(apiServiceProvider);
  return api.currentUser;
});

// Habits Provider
final habitsProvider = StateNotifierProvider<HabitsNotifier, AsyncValue<List<Habit>>>((ref) {
  return HabitsNotifier(ref);
});

class HabitsNotifier extends StateNotifier<AsyncValue<List<Habit>>> {
  final Ref _ref;
  
  HabitsNotifier(this._ref) : super(const AsyncValue.loading()) {
    loadHabits();
  }
  
  Future<void> loadHabits() async {
    state = const AsyncValue.loading();
    try {
      final api = _ref.read(apiServiceProvider);
      final habits = await api.getHabits();
      state = AsyncValue.data(habits);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }
  
  Future<void> addHabit(Habit habit) async {
    try {
      final api = _ref.read(apiServiceProvider);
      final newHabit = await api.createHabit(habit);
      state.whenData((habits) {
        state = AsyncValue.data([newHabit, ...habits]);
      });
    } catch (e) {
      // Handle error
    }
  }
  
  Future<void> completeHabit(String habitId) async {
    try {
      final api = _ref.read(apiServiceProvider);
      await api.completeHabit(habitId);
      state.whenData((habits) {
        state = AsyncValue.data(
          habits.map((h) => h.id == habitId 
            ? h.copyWith(streakCount: h.streakCount + 1, isCompletedToday: true)
            : h
          ).toList(),
        );
      });
    } catch (e) {
      // Handle error
    }
  }
  
  Future<void> deleteHabit(String habitId) async {
    try {
      final api = _ref.read(apiServiceProvider);
      await api.deleteHabit(habitId);
      state.whenData((habits) {
        state = AsyncValue.data(habits.where((h) => h.id != habitId).toList());
      });
    } catch (e) {
      // Handle error
    }
  }
}

// Stats Provider
final statsProvider = FutureProvider<HabitStats>((ref) async {
  final api = ref.watch(apiServiceProvider);
  return api.getStats();
});

// Achievements Provider
final achievementsProvider = FutureProvider<List<Achievement>>((ref) async {
  final api = ref.watch(apiServiceProvider);
  return api.getAchievements();
});

// Selected Category Filter
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

// Filtered Habits
final filteredHabitsProvider = Provider<AsyncValue<List<Habit>>>((ref) {
  final category = ref.watch(selectedCategoryProvider);
  final habitsAsync = ref.watch(habitsProvider);
  
  return habitsAsync.when(
    data: (habits) {
      if (category == null) return AsyncValue.data(habits);
      return AsyncValue.data(habits.where((h) => h.category == category).toList());
    },
    loading: () => const AsyncValue.loading(),
    error: (e, st) => AsyncValue.error(e, st),
  );
});
