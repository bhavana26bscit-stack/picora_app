/// Core domain models for the Picora Cultural & Heritage Flutter application.
library;

enum AppLanguage { en, ta, hi }

enum AppThemePreference { system, light, dark }

class HeritageItem {
  const HeritageItem({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.category,
    required this.origin,
    required this.zone,
    required this.period,
    required this.imagePath,
    required this.description,
    required this.historicalBackground,
    required this.culturalImportance,
    required this.facts,
    this.isUnesco = false,
    this.isFeatured = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final String category;
  final String origin;
  final String zone;
  final String period;
  final String imagePath;
  final String description;
  final String historicalBackground;
  final String culturalImportance;
  final List<String> facts;
  final bool isUnesco;
  final bool isFeatured;
}

class MapPin {
  const MapPin({
    required this.id,
    required this.label,
    required this.type,
    required this.place,
    required this.region,
    required this.lat,
    required this.lng,
    required this.x,
    required this.y,
    required this.itemId,
  });

  final String id;
  final String label;
  final String type;
  final String place;
  final String region;
  final double lat;
  final double lng;
  final double x;
  final double y;
  final String itemId;
}

class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.topic,
    required this.imagePath,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.explanation,
    required this.relatedItemId,
  });

  final String id;
  final String topic;
  final String imagePath;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String explanation;
  final String relatedItemId;
}

class LearningLesson {
  const LearningLesson({
    required this.id,
    required this.number,
    required this.title,
    required this.duration,
    required this.level,
    required this.imagePath,
    required this.intro,
    required this.takeaways,
    required this.exampleNote,
  });

  final String id;
  final String number;
  final String title;
  final String duration;
  final String level;
  final String imagePath;
  final String intro;
  final List<String> takeaways;
  final String exampleNote;
}

class CulturalFact {
  const CulturalFact({required this.topic, required this.fact});

  final String topic;
  final String fact;
}

class HeritageNote {
  const HeritageNote({
    required this.id,
    required this.itemId,
    required this.title,
    required this.body,
    required this.updatedAt,
  });

  final String id;
  final String itemId;
  final String title;
  final String body;
  final DateTime updatedAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'itemId': itemId,
        'title': title,
        'body': body,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory HeritageNote.fromJson(Map<String, dynamic> json) => HeritageNote(
        id: json['id'] as String? ?? '',
        itemId: json['itemId'] as String? ?? '',
        title: json['title'] as String? ?? '',
        body: json['body'] as String? ?? '',
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class QuizResultRecord {
  const QuizResultRecord({
    required this.id,
    required this.topic,
    required this.score,
    required this.total,
    required this.completedAt,
  });

  final String id;
  final String topic;
  final int score;
  final int total;
  final DateTime completedAt;

  int get percentage => total == 0 ? 0 : ((score / total) * 100).round();

  Map<String, dynamic> toJson() => {
        'id': id,
        'topic': topic,
        'score': score,
        'total': total,
        'completedAt': completedAt.toIso8601String(),
      };

  factory QuizResultRecord.fromJson(Map<String, dynamic> json) => QuizResultRecord(
        id: json['id'] as String? ?? '',
        topic: json['topic'] as String? ?? 'All Topics',
        score: (json['score'] as num?)?.toInt() ?? 0,
        total: (json['total'] as num?)?.toInt() ?? 0,
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final DateTime createdAt;

  UserAccount copyWith({String? name, String? passwordHash}) => UserAccount(
        id: id,
        name: name ?? this.name,
        email: email,
        passwordHash: passwordHash ?? this.passwordHash,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        id: json['id'] as String? ?? '',
        name: json['name'] as String? ?? '',
        email: json['email'] as String? ?? '',
        passwordHash: json['passwordHash'] as String? ?? '',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.now(),
      );
}

class NotificationSettings {
  const NotificationSettings({
    this.dailyDiscovery = true,
    this.quizReminders = true,
    this.soundEffects = true,
  });

  final bool dailyDiscovery;
  final bool quizReminders;
  final bool soundEffects;

  NotificationSettings copyWith({
    bool? dailyDiscovery,
    bool? quizReminders,
    bool? soundEffects,
  }) =>
      NotificationSettings(
        dailyDiscovery: dailyDiscovery ?? this.dailyDiscovery,
        quizReminders: quizReminders ?? this.quizReminders,
        soundEffects: soundEffects ?? this.soundEffects,
      );

  Map<String, dynamic> toJson() => {
        'dailyDiscovery': dailyDiscovery,
        'quizReminders': quizReminders,
        'soundEffects': soundEffects,
      };

  factory NotificationSettings.fromJson(Map<String, dynamic> json) => NotificationSettings(
        dailyDiscovery: json['dailyDiscovery'] as bool? ?? true,
        quizReminders: json['quizReminders'] as bool? ?? true,
        soundEffects: json['soundEffects'] as bool? ?? true,
      );
}
