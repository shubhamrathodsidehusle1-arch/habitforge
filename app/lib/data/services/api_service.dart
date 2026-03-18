import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/constants/app_constants.dart';
import '../models/habit_model.dart';

class ApiService {
  late final SupabaseClient _client;
  
  ApiService() {
    _client = SupabaseClient(
      AppConstants.supabaseUrl,
      AppConstants.supabaseAnonKey,
    );
  }
  
  // Auth
  Future<AuthResponse> signUp(String email, String password) async {
    return await _client.auth.signUp(email: email, password: password);
  }
  
  Future<AuthResponse> signIn(String email, String password) async {
    return await _client.auth.signInWithPassword(email: email, password: password);
  }
  
  Future<void> signOut() async {
    await _client.auth.signOut();
  }
  
  User? get currentUser => _client.auth.currentUser;
  
  // Habits
  Future<List<Habit>> getHabits() async {
    final user = currentUser;
    if (user == null) return [];
    
    final response = await _client
        .from('habits')
        .select()
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
    
    return response.map((json) => _habitFromJson(json)).toList();
  }
  
  Future<Habit> createHabit(Habit habit) async {
    final user = currentUser;
    if (user == null) throw Exception('Not authenticated');
    
    final response = await _client
        .from('habits')
        .insert({
          'user_id': user.id,
          'name': habit.name,
          'description': habit.description,
          'category': habit.category,
          'frequency': habit.frequency,
          'tiny_step': habit.tinyStep,
          'anchor': habit.anchor,
        })
        .select()
        .single();
    
    return _habitFromJson(response);
  }
  
  Future<void> completeHabit(String habitId) async {
    final user = currentUser;
    if (user == null) throw Exception('Not authenticated');
    
    // Add log
    await _client.from('habit_logs').insert({
      'habit_id': habitId,
      'user_id': user.id,
      'completed': true,
    });
    
    // Update streak
    await _client.rpc('increment_habit_streak', params: {'habit_id': habitId});
  }
  
  Future<void> deleteHabit(String habitId) async {
    await _client.from('habits').delete().eq('id', habitId);
  }
  
  // Achievements
  Future<List<Achievement>> getAchievements() async {
    final user = currentUser;
    if (user == null) return [];
    
    final response = await _client
        .from('achievements')
        .select()
        .eq('user_id', user.id)
        .order('earned_at', ascending: false);
    
    return response.map((json) => _achievementFromJson(json)).toList();
  }
  
  // Stats
  Future<HabitStats> getStats() async {
    final user = currentUser;
    if (user == null) return HabitStats();
    
    // Get habits count
    final habitsRes = await _client
        .from('habits')
        .select('id', count: CountOption.exact)
        .eq('user_id', user.id);
    
    // Get completions today
    final today = DateTime.now();
    final todayStr = '${today.year}-${today.month.toString().padLeft(2, '0')}-${today.day.toString().padLeft(2, '0')}';
    
    final completionsRes = await _client
        .from('habit_logs')
        .select('id', count: CountOption.exact)
        .eq('user_id', user.id)
        .gte('created_at', '$todayStrT00:00:00Z');
    
    return HabitStats(
      totalHabits: habitsRes.count ?? 0,
      activeHabits: habitsRes.count ?? 0,
      currentStreak: 5, // Mock
      totalCompletions: completionsRes.count ?? 0,
    );
  }
  
  // AI Generate Habit Program
  Future<List<Map<String, String>>> generateHabitProgram(String goal) async {
    // This would call your backend with OpenAI
    // Mock response
    return [
      {'name': 'Morning Stretch', 'tinyStep': 'Stretch for 10 seconds', 'anchor': 'After waking up'},
      {'name': 'Drink Water', 'tinyStep': 'Drink one glass', 'anchor': 'After morning coffee'},
      {'name': 'Plan Day', 'tinyStep': 'Write 3 priorities', 'anchor': 'After breakfast'},
    ];
  }
  
  // Helpers
  Habit _habitFromJson(Map<String, dynamic> json) {
    return Habit(
      id: json['id'],
      userId: json['user_id'],
      name: json['name'],
      description: json['description'],
      category: json['category'] ?? 'Productivity',
      frequency: json['frequency'] ?? 'daily',
      tinyStep: json['tiny_step'] ?? '',
      anchor: json['anchor'],
      streakCount: json['streak_count'] ?? 0,
      totalCompletions: json['total_completions'] ?? 0,
      createdAt: DateTime.parse(json['created_at']),
    );
  }
  
  Achievement _achievementFromJson(Map<String, dynamic> json) {
    return Achievement(
      id: json['id'],
      userId: json['user_id'],
      badgeId: json['badge_type'],
      name: json['name'] ?? '',
      icon: json['icon'] ?? '🏆',
      description: json['description'] ?? '',
      earnedAt: DateTime.parse(json['earned_at']),
    );
  }
}
