import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../core/app_strings.dart';
import '../models/heritage_item.dart';
import '../services/auth_service.dart';
import '../services/heritage_repository.dart';
import '../services/storage_service.dart';

/// Central reactive state store for Picora using built-in [ChangeNotifier].
class AppState extends ChangeNotifier {
  AppState({
    StorageService? storage,
    HeritageRepository? repository,
  })  : storage = storage ?? StorageService(),
        repository = repository ?? const HeritageRepository() {
    authService = AuthService(this.storage);
  }

  final StorageService storage;
  final HeritageRepository repository;
  late final AuthService authService;

  bool isInitializing = true;
  String? initError;

  int currentTab = 0;
  String explorerCategoryFilter = 'All';

  AppLanguage language = AppLanguage.en;
  AppThemePreference themePreference = AppThemePreference.light;
  NotificationSettings notifications = const NotificationSettings();

  final Set<String> savedPhotoIds = {};
  final Set<String> savedDiscoveryIds = {};
  final Set<String> completedLessonIds = {};
  final List<HeritageNote> notes = [];
  final List<QuizResultRecord> quizHistory = [];

  UserAccount? currentUser;

  String tr(String key) => AppStrings.tr(language, key);

  ThemeMode get themeMode => switch (themePreference) {
        AppThemePreference.system => ThemeMode.system,
        AppThemePreference.light => ThemeMode.light,
        AppThemePreference.dark => ThemeMode.dark,
      };

  int get totalSavedCount => savedPhotoIds.length + savedDiscoveryIds.length + notes.length;

  int get bestQuizPercentage {
    if (quizHistory.isEmpty) return 0;
    return quizHistory.map((r) => r.percentage).reduce((a, b) => a > b ? a : b);
  }

  String get learnerRank {
    final pts = quizHistory.fold<int>(0, (sum, r) => sum + r.score) +
        completedLessonIds.length * 3 +
        savedPhotoIds.length;
    if (pts >= 40) return 'Heritage Scholar';
    if (pts >= 22) return 'Culture Curator';
    if (pts >= 10) return 'History Explorer';
    return 'Curious Beginner';
  }

  Future<void> initialize() async {
    isInitializing = true;
    initError = null;
    notifyListeners();

    try {
      await storage.init();

      language = AppStrings.parseLanguage(storage.getString(AppConstants.keyLanguage));

      final themeRaw = storage.getString(AppConstants.keyTheme);
      themePreference = switch (themeRaw) {
        'dark' => AppThemePreference.dark,
        'system' => AppThemePreference.system,
        _ => AppThemePreference.light,
      };

      final notifJson = storage.getJsonMap(AppConstants.keyNotifications);
      if (notifJson != null) {
        notifications = NotificationSettings.fromJson(notifJson);
      }

      savedPhotoIds
        ..clear()
        ..addAll(storage.getStringList(AppConstants.keySavedPhotos));
      savedDiscoveryIds
        ..clear()
        ..addAll(storage.getStringList(AppConstants.keySavedDiscoveries));
      completedLessonIds
        ..clear()
        ..addAll(storage.getStringList(AppConstants.keyCompletedLessons));

      notes
        ..clear()
        ..addAll(storage.getJsonList(AppConstants.keyNotes).map(HeritageNote.fromJson));
      quizHistory
        ..clear()
        ..addAll(storage.getJsonList(AppConstants.keyQuizHistory).map(QuizResultRecord.fromJson));

      currentUser = authService.getCurrentUser();
    } catch (e) {
      initError = 'Could not load saved data: $e';
    } finally {
      isInitializing = false;
      notifyListeners();
    }
  }

  void setTab(int index) {
    if (index < 0 || index > 4) return;
    if (currentTab == index) return;
    currentTab = index;
    notifyListeners();
  }

  void openExplorerWithCategory(String category) {
    explorerCategoryFilter = category;
    currentTab = 1;
    notifyListeners();
  }

  void clearExplorerCategoryPreset() {
    explorerCategoryFilter = 'All';
  }

  // --- Saved Photos ---
  bool isPhotoSaved(String id) => savedPhotoIds.contains(id);

  Future<bool> toggleSavePhoto(String id) async {
    final added = savedPhotoIds.add(id);
    if (!added) {
      savedPhotoIds.remove(id);
    }
    notifyListeners();
    await storage.setStringList(AppConstants.keySavedPhotos, savedPhotoIds.toList());
    return added;
  }

  // --- Saved Discoveries ---
  bool isDiscoverySaved(String id) => savedDiscoveryIds.contains(id);

  Future<bool> toggleSaveDiscovery(String id) async {
    final added = savedDiscoveryIds.add(id);
    if (!added) {
      savedDiscoveryIds.remove(id);
    }
    notifyListeners();
    await storage.setStringList(AppConstants.keySavedDiscoveries, savedDiscoveryIds.toList());
    return added;
  }

  // --- Notes ---
  Future<void> addOrUpdateNote({
    String? id,
    required String itemId,
    required String title,
    required String body,
  }) async {
    final note = HeritageNote(
      id: id ?? 'note_${DateTime.now().millisecondsSinceEpoch}',
      itemId: itemId,
      title: title.trim(),
      body: body.trim(),
      updatedAt: DateTime.now(),
    );
    notes.removeWhere((n) => n.id == note.id);
    notes.insert(0, note);
    notifyListeners();
    await storage.setJsonList(AppConstants.keyNotes, notes.map((n) => n.toJson()).toList());
  }

  Future<void> deleteNote(String id) async {
    notes.removeWhere((n) => n.id == id);
    notifyListeners();
    await storage.setJsonList(AppConstants.keyNotes, notes.map((n) => n.toJson()).toList());
  }

  // --- Quiz & Lessons ---
  Future<void> recordQuizResult({
    required String topic,
    required int score,
    required int total,
  }) async {
    final rec = QuizResultRecord(
      id: 'quiz_${DateTime.now().millisecondsSinceEpoch}',
      topic: topic,
      score: score,
      total: total,
      completedAt: DateTime.now(),
    );
    quizHistory.insert(0, rec);
    if (quizHistory.length > 30) {
      quizHistory.removeRange(30, quizHistory.length);
    }
    notifyListeners();
    await storage.setJsonList(AppConstants.keyQuizHistory, quizHistory.map((q) => q.toJson()).toList());
  }

  bool isLessonCompleted(String id) => completedLessonIds.contains(id);

  Future<void> toggleLessonCompleted(String id) async {
    if (!completedLessonIds.add(id)) {
      completedLessonIds.remove(id);
    }
    notifyListeners();
    await storage.setStringList(AppConstants.keyCompletedLessons, completedLessonIds.toList());
  }

  // --- Settings ---
  Future<void> setLanguage(AppLanguage lang) async {
    if (language == lang) return;
    language = lang;
    notifyListeners();
    await storage.setString(AppConstants.keyLanguage, AppStrings.languageCode(lang));
  }

  Future<void> setThemePreference(AppThemePreference pref) async {
    if (themePreference == pref) return;
    themePreference = pref;
    notifyListeners();
    final raw = switch (pref) {
      AppThemePreference.dark => 'dark',
      AppThemePreference.system => 'system',
      AppThemePreference.light => 'light',
    };
    await storage.setString(AppConstants.keyTheme, raw);
  }

  Future<void> updateNotifications(NotificationSettings next) async {
    notifications = next;
    notifyListeners();
    await storage.setJsonMap(AppConstants.keyNotifications, next.toJson());
  }

  Future<void> resetProgress() async {
    quizHistory.clear();
    completedLessonIds.clear();
    notifyListeners();
    await storage.remove(AppConstants.keyQuizHistory);
    await storage.remove(AppConstants.keyCompletedLessons);
  }

  Future<void> clearSavedItems() async {
    savedPhotoIds.clear();
    savedDiscoveryIds.clear();
    notes.clear();
    notifyListeners();
    await storage.remove(AppConstants.keySavedPhotos);
    await storage.remove(AppConstants.keySavedDiscoveries);
    await storage.remove(AppConstants.keyNotes);
  }

  // --- Auth ---
  Future<AuthResult> signUp({
    required String name,
    required String email,
    required String password,
    required String confirmPassword,
  }) async {
    final res = await authService.signUp(
      name: name,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
    );
    if (res.success) {
      currentUser = res.user;
      notifyListeners();
    }
    return res;
  }

  Future<AuthResult> signIn({
    required String email,
    required String password,
  }) async {
    final res = await authService.signIn(email: email, password: password);
    if (res.success) {
      currentUser = res.user;
      notifyListeners();
    }
    return res;
  }

  Future<AuthResult> updateProfileName(String name) async {
    final res = await authService.updateDisplayName(name);
    if (res.success) {
      currentUser = res.user;
      notifyListeners();
    }
    return res;
  }

  Future<AuthResult> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) {
    return authService.changePassword(
      currentPassword: currentPassword,
      newPassword: newPassword,
      confirmPassword: confirmPassword,
    );
  }

  Future<void> logout() async {
    await authService.logout();
    currentUser = null;
    notifyListeners();
  }

  Future<void> deleteAccount() async {
    await authService.deleteCurrentAccount();
    currentUser = null;
    notifyListeners();
  }
}

/// Lightweight [InheritedNotifier] exposing [AppState] across the widget tree.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required super.child,
  }) : super(notifier: state);

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree.');
    return scope!.notifier!;
  }

  static AppState read(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope not found in widget tree.');
    return scope!.notifier!;
  }
}
