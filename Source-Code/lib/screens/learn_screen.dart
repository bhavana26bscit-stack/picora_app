import 'package:material_ui/material_ui.dart';

import '../providers/app_state.dart';
import '../widgets/heritage_image.dart';

class LearnScreen extends StatelessWidget {
  const LearnScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final lessons = state.repository.allLessons;
    final facts = state.repository.allFacts;
    final scheme = Theme.of(context).colorScheme;

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text(state.tr('learningStudio')),
          bottom: TabBar(
            tabs: [
              Tab(text: 'Lessons (${state.completedLessonIds.length}/${lessons.length})'),
              Tab(text: 'Cultural Facts (${facts.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: lessons.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final lesson = lessons[index];
                final done = state.isLessonCompleted(lesson.id);
                return Card(
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        height: 140,
                        width: double.infinity,
                        child: HeritageImage(assetPath: lesson.imagePath, cacheWidth: 640),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Chip(label: Text('Lesson ${lesson.number} · ${lesson.duration}')),
                                const SizedBox(width: 8),
                                Chip(label: Text(lesson.level)),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              lesson.title,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                            ),
                            const SizedBox(height: 6),
                            Text(lesson.intro, style: const TextStyle(height: 1.45)),
                            const SizedBox(height: 10),
                            ...lesson.takeaways.map((t) => Padding(
                                  padding: const EdgeInsets.only(bottom: 6),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Icon(Icons.arrow_right_rounded, color: scheme.primary, size: 18),
                                      Expanded(child: Text(t, style: const TextStyle(fontSize: 13))),
                                    ],
                                  ),
                                )),
                            if (lesson.exampleNote.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: scheme.primary.withValues(alpha: 0.08),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(lesson.exampleNote, style: const TextStyle(fontSize: 12.5)),
                              ),
                            ],
                            const SizedBox(height: 12),
                            Align(
                              alignment: Alignment.centerRight,
                              child: done
                                  ? OutlinedButton.icon(
                                      onPressed: () => state.toggleLessonCompleted(lesson.id),
                                      icon: const Icon(Icons.check_circle_rounded, size: 18),
                                      label: const Text('Completed'),
                                    )
                                  : FilledButton.icon(
                                      onPressed: () => state.toggleLessonCompleted(lesson.id),
                                      icon: const Icon(Icons.check_rounded, size: 18),
                                      label: const Text('Mark Complete'),
                                    ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: facts.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final fact = facts[index];
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: scheme.primary.withValues(alpha: 0.12),
                      child: Icon(Icons.lightbulb_outline_rounded, color: scheme.primary),
                    ),
                    title: Text(fact.topic, style: TextStyle(fontWeight: FontWeight.w800, color: scheme.primary, fontSize: 12.5)),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(fact.fact, style: const TextStyle(height: 1.4)),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
