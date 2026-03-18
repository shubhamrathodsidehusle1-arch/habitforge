class Habit {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String category;
  final String frequency;
  final String tinyStep;
  final String? anchor;
  final int streakCount;
  final int totalCompletions;
  final DateTime createdAt;
  final bool isCompletedToday;

  Habit({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.category,
    required this.frequency,
    required this.tinyStep,
    this.anchor,
    this.streakCount = 0,
    this.totalCompletions = 0,
    required this.createdAt,
    this.isCompletedToday = false,
  });

  Habit copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    String? category,
    String? frequency,
    String? tinyStep,
    String? anchor,
    int? streakCount,
    int? totalCompletions,
    DateTime? createdAt,
    bool? isCompletedToday,
  }) {
    return Habit(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      tinyStep: tinyStep ?? this.tinyStep,
      anchor: anchor ?? this.anchor,
      streakCount: streakCount ?? this.streakCount,
      totalCompletions: totalCompletions ?? this.totalCompletions,
      createdAt: createdAt ?? this.createdAt,
      isCompletedToday: isCompletedToday ?? this.isCompletedToday,
    );
  }
}

class HabitLog {
  final String id;
  final String habitId;
  final bool completed;
  final String? notes;
  final DateTime createdAt;

  HabitLog({
    required this.id,
    required this.habitId,
    required this.completed,
    this.notes,
    required this.createdAt,
  });
}

class Achievement {
  final String id;
  final String userId;
  final String badgeId;
  final String name;
  final String icon;
  final String description;
  final DateTime earnedAt;

  Achievement({
    required this.id,
    required this.userId,
    required this.badgeId,
    required this.name,
    required this.icon,
    required this.description,
    required this.earnedAt,
  });
}

class UserProfile {
  final String id;
  final String? email;
  final String? username;
  final String? avatarUrl;
  final bool isPremium;
  final DateTime? premiumUntil;

  UserProfile({
    required this.id,
    this.email,
    this.username,
    this.avatarUrl,
    this.isPremium = false,
    this.premiumUntil,
  });
}

class HabitStats {
  final int totalHabits;
  final int activeHabits;
  final int currentStreak;
  final int longestStreak;
  final double completionRate;
  final int totalCompletions;
  final List<int> weeklyData;

  HabitStats({
    this.totalHabits = 0,
    this.activeHabits = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.completionRate = 0.0,
    this.totalCompletions = 0,
    this.weeklyData = const [0, 0, 0, 0, 0, 0, 0],
  });
}
