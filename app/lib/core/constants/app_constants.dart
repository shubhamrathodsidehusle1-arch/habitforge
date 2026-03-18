class AppConstants {
  static const String appName = 'HabitForge';
  static const String supabaseUrl = 'https://your-project.supabase.co';
  static const String supabaseAnonKey = 'your-anon-key';
}

class HabitCategories {
  static const List<String> categories = [
    'Health & Fitness',
    'Productivity',
    'Learning',
    'Mindfulness',
    'Finance',
    'Relationships',
    'Creativity',
    'Career',
  ];
}

class HabitFrequencies {
  static const Map<String, String> frequencies = {
    'daily': 'Every Day',
    'weekdays': 'Weekdays',
    'weekends': 'Weekends',
    'weekly': 'Weekly',
    'custom': 'Custom',
  };
}

class AchievementBadges {
  static const List<Map<String, dynamic>> badges = [
    {'id': 'first_habit', 'name': 'First Step', 'icon': '🌱', 'description': 'Create your first habit'},
    {'id': 'week_streak', 'name': 'Week Warrior', 'icon': '🔥', 'description': '7 day streak'},
    {'id': 'month_streak', 'name': 'Monthly Master', 'icon': '⭐', 'description': '30 day streak'},
    {'id': 'perfect_week', 'name': 'Perfect Week', 'icon': '💯', 'description': 'Complete all habits for 7 days'},
    {'id': 'early_bird', 'name': 'Early Bird', 'icon': '🌅', 'description': 'Complete habit before 6 AM'},
    {'id': 'night_owl', 'name': 'Night Owl', 'icon': '🦉', 'description': 'Complete habit after 10 PM'},
    {'id': 'category_master', 'name': 'Category Master', 'icon': '🏆', 'description': 'Complete 30 days in one category'},
    {'id': 'challenger', 'name': 'Challenger', 'icon': '🎯', 'description': 'Join 5 community challenges'},
  ];
}

class TinyHabitsTemplates {
  static const List<Map<String, String>> templates = [
    {'name': 'Morning Stretch', 'tinyStep': 'Stretch for 10 seconds after waking', 'anchor': 'After I get out of bed'},
    {'name': 'Drink Water', 'tinyStep': 'Drink one glass of water', 'anchor': 'After my morning coffee'},
    {'name': 'Read', 'tinyStep': 'Read one page', 'anchor': 'Before bed'},
    {'name': 'Meditate', 'tinyStep': 'Breathe deeply 3 times', 'anchor': 'After my morning coffee'},
    {'name': 'Gratitude', 'tinyStep': 'Write one thing I\'m grateful for', 'anchor': 'Before breakfast'},
    {'name': 'Exercise', 'tinyStep': 'Do 1 pushup', 'anchor': 'After morning coffee'},
    {'name': 'No Phone', 'tinyStep': 'Put phone in another room for 5 minutes', 'anchor': 'While eating meals'},
  ];
}
