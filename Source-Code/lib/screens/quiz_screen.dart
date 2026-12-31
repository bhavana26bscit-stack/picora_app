import 'package:material_ui/material_ui.dart';

import '../models/heritage_item.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../widgets/heritage_image.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key});

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  String _selectedTopic = 'All Topics';
  int _questionCount = 5;

  bool _inProgress = false;
  bool _finished = false;
  List<QuizQuestion> _activeQuestions = [];
  int _currentIndex = 0;
  int _score = 0;
  int? _pickedOption;

  List<String> _topics(AppState state) {
    final set = <String>{'All Topics'};
    for (final q in state.repository.allQuizQuestions) {
      set.add(q.topic);
    }
    return set.toList();
  }

  void _startQuiz(AppState state) {
    final pool = state.repository.allQuizQuestions.where((q) {
      if (_selectedTopic == 'All Topics') return true;
      return q.topic == _selectedTopic;
    }).toList();
    pool.shuffle();
    final picked = pool.take(_questionCount.clamp(1, pool.length)).toList();

    setState(() {
      _activeQuestions = picked;
      _currentIndex = 0;
      _score = 0;
      _pickedOption = null;
      _inProgress = true;
      _finished = false;
    });
  }

  void _answer(int optionIndex) {
    if (_pickedOption != null) return;
    final q = _activeQuestions[_currentIndex];
    setState(() {
      _pickedOption = optionIndex;
      if (optionIndex == q.correctIndex) {
        _score++;
      }
    });
  }

  Future<void> _next(AppState state) async {
    if (_currentIndex + 1 < _activeQuestions.length) {
      setState(() {
        _currentIndex++;
        _pickedOption = null;
      });
    } else {
      await state.recordQuizResult(
        topic: _selectedTopic,
        score: _score,
        total: _activeQuestions.length,
      );
      if (!mounted) return;
      setState(() {
        _inProgress = false;
        _finished = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (_inProgress && _activeQuestions.isNotEmpty) {
      return _buildQuestionView(context, state);
    }
    if (_finished && _activeQuestions.isNotEmpty) {
      return _buildResultView(context, state);
    }
    return _buildSetupView(context, state);
  }

  Widget _buildSetupView(BuildContext context, AppState state) {
    final scheme = Theme.of(context).colorScheme;
    final topics = _topics(state);

    return ListView(
      key: const ValueKey('quiz-setup-view'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF0EA5E9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                state.tr('quizTitle'),
                style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 6),
              const Text(
                'Test your knowledge of Indian monuments, temples, textiles, art forms, and living traditions.',
                style: TextStyle(color: Colors.white70, fontSize: 13.5),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  _StatBadge(label: 'Attempts', value: '${state.quizHistory.length}'),
                  const SizedBox(width: 12),
                  _StatBadge(label: 'Best Score', value: '${state.bestQuizPercentage}%'),
                  const SizedBox(width: 12),
                  _StatBadge(label: 'Questions', value: '${state.repository.allQuizQuestions.length}'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Text('Select Topic', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: topics.map((t) {
            final sel = t == _selectedTopic;
            return ChoiceChip(
              label: Text(t),
              selected: sel,
              onSelected: (_) => setState(() => _selectedTopic = t),
            );
          }).toList(),
        ),
        const SizedBox(height: 20),
        Text('Quiz Length', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 10),
        SegmentedButton<int>(
          segments: const [
            ButtonSegment(value: 5, label: Text('5 Questions')),
            ButtonSegment(value: 10, label: Text('10 Questions')),
            ButtonSegment(value: 20, label: Text('All')),
          ],
          selected: {_questionCount},
          onSelectionChanged: (s) => setState(() => _questionCount = s.first),
        ),
        const SizedBox(height: 22),
        FilledButton.icon(
          onPressed: () => _startQuiz(state),
          icon: const Icon(Icons.play_arrow_rounded),
          label: Text(state.tr('startQuiz')),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.of(context).pushNamed(AppRoutes.learn),
          icon: const Icon(Icons.menu_book_rounded),
          label: Text(state.tr('learningStudio')),
        ),
        if (state.quizHistory.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text('Recent Scores', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ...state.quizHistory.take(5).map((rec) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: scheme.primary.withValues(alpha: 0.12),
                      child: Text(
                        '${rec.percentage}%',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: scheme.primary),
                      ),
                    ),
                    title: Text(rec.topic, style: const TextStyle(fontWeight: FontWeight.w700)),
                    subtitle: Text('${rec.score}/${rec.total} correct'),
                  ),
                ),
              )),
        ],
      ],
    );
  }

  Widget _buildQuestionView(BuildContext context, AppState state) {
    final q = _activeQuestions[_currentIndex];
    final answered = _pickedOption != null;
    final isCorrect = _pickedOption == q.correctIndex;
    final progress = (_currentIndex + 1) / _activeQuestions.length;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      key: ValueKey('quiz-q-$_currentIndex'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Question ${_currentIndex + 1} of ${_activeQuestions.length}',
              style: TextStyle(fontWeight: FontWeight.w800, color: scheme.primary),
            ),
            Text(
              '${state.tr('score')}: $_score',
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(value: progress, minHeight: 8),
        ),
        const SizedBox(height: 14),
        Card(
          clipBehavior: Clip.antiAlias,
          child: SizedBox(
            height: 190,
            width: double.infinity,
            child: HeritageImage(assetPath: q.imagePath, cacheWidth: 720),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          q.question,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 14),
        ...List.generate(q.options.length, (i) {
          Color? bg;
          Color? border;
          IconData? icon;
          if (answered) {
            if (i == q.correctIndex) {
              bg = const Color(0xFFDCFCE7);
              border = const Color(0xFF16A34A);
              icon = Icons.check_circle_rounded;
            } else if (i == _pickedOption) {
              bg = const Color(0xFFFEE2E2);
              border = const Color(0xFFDC2626);
              icon = Icons.cancel_rounded;
            }
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Material(
              color: bg ?? Theme.of(context).cardTheme.color,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: border ?? scheme.outlineVariant, width: answered && (i == q.correctIndex || i == _pickedOption) ? 1.8 : 1),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: answered ? null : () => _answer(i),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          q.options[i],
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: answered && (i == q.correctIndex || i == _pickedOption)
                                ? const Color(0xFF0F172A)
                                : null,
                          ),
                        ),
                      ),
                      if (icon != null)
                        Icon(
                          icon,
                          color: i == q.correctIndex ? const Color(0xFF16A34A) : const Color(0xFFDC2626),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }),
        if (answered) ...[
          const SizedBox(height: 6),
          Card(
            color: isCorrect ? const Color(0xFFECFDF5) : const Color(0xFFFEF2F2),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCorrect ? state.tr('correct') : '${state.tr('incorrect')} — Answer: ${q.options[q.correctIndex]}',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: isCorrect ? const Color(0xFF15803D) : const Color(0xFFB91C1C),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${state.tr('explanation')}: ${q.explanation}',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton(
            onPressed: () => _next(state),
            child: Text(
              _currentIndex + 1 < _activeQuestions.length ? state.tr('nextQuestion') : state.tr('finishQuiz'),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildResultView(BuildContext context, AppState state) {
    final pct = ((_score / _activeQuestions.length) * 100).round();
    final scheme = Theme.of(context).colorScheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: scheme.primary.withValues(alpha: 0.14),
                  child: Icon(
                    pct >= 80 ? Icons.emoji_events_rounded : Icons.school_rounded,
                    size: 40,
                    color: scheme.primary,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  '$pct%',
                  style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800, color: scheme.primary),
                ),
                Text(
                  '$_score / ${_activeQuestions.length} Correct',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 8),
                Text(
                  pct >= 80
                      ? 'Outstanding knowledge of Indian cultural heritage!'
                      : pct >= 50
                          ? 'Great effort! Explore the Learning Studio to master even more.'
                          : 'Good start! Browse photographs and facts to boost your score.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _startQuiz(state),
                    icon: const Icon(Icons.replay_rounded),
                    label: Text(state.tr('retakeQuiz')),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () => setState(() => _finished = false),
                    child: const Text('Back to Quiz Topics'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatBadge extends StatelessWidget {
  const _StatBadge({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          children: [
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 17, fontWeight: FontWeight.w800)),
            Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
          ],
        ),
      ),
    );
  }
}
