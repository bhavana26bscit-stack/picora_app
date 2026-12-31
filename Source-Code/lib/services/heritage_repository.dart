import '../data/heritage_data.dart';
import '../models/heritage_item.dart';

/// Synchronous offline access to curated Picora heritage data.
class HeritageRepository {
  const HeritageRepository();

  List<HeritageItem> get allItems => HeritageData.items;

  List<MapPin> get allPins => HeritageData.mapPins;

  List<QuizQuestion> get allQuizQuestions => HeritageData.quizQuestions;

  List<LearningLesson> get allLessons => HeritageData.lessons;

  List<CulturalFact> get allFacts => HeritageData.facts;

  HeritageItem? findById(String id) {
    for (final item in allItems) {
      if (item.id == id) return item;
    }
    return null;
  }

  List<HeritageItem> get featuredItems {
    final list = allItems.where((e) => e.isFeatured).toList();
    return list.isNotEmpty ? list.take(6).toList() : allItems.take(6).toList();
  }

  List<HeritageItem> get dailyDiscoveries {
    final daySeed = DateTime.now().day;
    final total = allItems.length;
    if (total == 0) return [];
    final results = <HeritageItem>[];
    for (var i = 0; i < 6 && i < total; i++) {
      results.add(allItems[(daySeed + i * 7) % total]);
    }
    return results;
  }

  List<HeritageItem> filter({
    String query = '',
    String category = 'All',
    String region = 'All Regions',
    bool sortAlpha = false,
  }) {
    final q = query.trim().toLowerCase();
    final filtered = allItems.where((item) {
      if (category != 'All' && item.category != category) return false;
      if (region != 'All Regions' && item.zone != region) return false;
      if (q.isNotEmpty) {
        final haystack = '${item.title} ${item.subtitle} ${item.origin} ${item.category} ${item.period} ${item.description}'.toLowerCase();
        if (!haystack.contains(q)) return false;
      }
      return true;
    }).toList();

    if (sortAlpha) {
      filtered.sort((a, b) => a.title.compareTo(b.title));
    }
    return filtered;
  }

  List<HeritageItem> relatedTo(HeritageItem item, {int limit = 6}) {
    final sameCategory = allItems.where((e) => e.id != item.id && e.category == item.category).toList();
    final sameZone = allItems.where((e) => e.id != item.id && e.category != item.category && e.zone == item.zone).toList();
    return [...sameCategory, ...sameZone].take(limit).toList();
  }

  int countByCategory(String category) {
    if (category == 'All') return allItems.length;
    return allItems.where((e) => e.category == category).length;
  }
}
