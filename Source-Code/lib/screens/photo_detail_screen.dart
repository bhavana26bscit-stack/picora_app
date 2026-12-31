import 'package:material_ui/material_ui.dart';

import '../models/heritage_item.dart';
import '../providers/app_state.dart';
import '../widgets/heritage_card.dart';
import '../widgets/heritage_image.dart';

class PhotoDetailScreen extends StatelessWidget {
  const PhotoDetailScreen({super.key, required this.item});

  final HeritageItem item;

  void _openFullScreenPhoto(BuildContext context) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Stack(
        children: [
          Center(
            child: InteractiveViewer(
              minScale: 1,
              maxScale: 4,
              child: HeritageImage(assetPath: item.imagePath, fit: BoxFit.contain, cacheWidth: 1280),
            ),
          ),
          Positioned(
            top: 40,
            right: 16,
            child: IconButton.filled(
              style: IconButton.styleFrom(backgroundColor: Colors.black54, foregroundColor: Colors.white),
              onPressed: () => Navigator.pop(ctx),
              icon: const Icon(Icons.close_rounded),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _addNoteForItem(BuildContext context, AppState state) async {
    final ctrl = TextEditingController(text: '${item.title}: ${item.description}');
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(state.tr('addNote')),
        content: TextField(
          controller: ctrl,
          maxLines: 5,
          decoration: const InputDecoration(labelText: 'Study Note / Description'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'))),
          FilledButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              await state.addOrUpdateNote(
                itemId: item.id,
                title: item.title,
                body: ctrl.text,
              );
              if (ctx.mounted) {
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Note saved to your Saved Collection!')),
                );
              }
            },
            child: Text(state.tr('save')),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final isSaved = state.isPhotoSaved(item.id);
    final isDiscoverySaved = state.isDiscoverySaved(item.id);
    final related = state.repository.relatedTo(item, limit: 6);
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 290,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              background: GestureDetector(
                onTap: () => _openFullScreenPhoto(context),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    HeritageImage(assetPath: item.imagePath, cacheWidth: 1080),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x55000000), Colors.transparent, Color(0xAA0B1220)],
                        ),
                      ),
                    ),
                    Positioned(
                      right: 14,
                      bottom: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.zoom_in_rounded, color: Colors.white, size: 16),
                            SizedBox(width: 4),
                            Text('Tap to zoom', style: TextStyle(color: Colors.white, fontSize: 11)),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              IconButton(
                tooltip: isSaved ? state.tr('saved') : state.tr('savePhoto'),
                onPressed: () async {
                  final added = await state.toggleSavePhoto(item.id);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(content: Text(added ? 'Saved "${item.title}"' : 'Removed from saved')),
                    );
                },
                icon: Icon(isSaved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded),
              ),
            ],
          ),
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            sliver: SliverList(
              delegate: SliverChildListDelegate([
                Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  children: [
                    Chip(
                      label: Text(item.category, style: TextStyle(fontWeight: FontWeight.w700, color: scheme.primary)),
                      backgroundColor: scheme.primary.withValues(alpha: 0.12),
                    ),
                    if (item.isUnesco)
                      const Chip(
                        avatar: Icon(Icons.verified_rounded, size: 16, color: Color(0xFF0369A1)),
                        label: Text('UNESCO Heritage', style: TextStyle(fontWeight: FontWeight.w700)),
                      ),
                    if (item.period.isNotEmpty) Chip(label: Text(item.period)),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  item.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  item.subtitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                ),
                const SizedBox(height: 14),

                // Action buttons row
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton.icon(
                      onPressed: () async {
                        final added = await state.toggleSavePhoto(item.id);
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text(added ? 'Saved photo!' : 'Removed photo')),
                        );
                      },
                      icon: Icon(isSaved ? Icons.bookmark_rounded : Icons.bookmark_add_outlined, size: 18),
                      label: Text(isSaved ? state.tr('saved') : state.tr('savePhoto')),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => state.toggleSaveDiscovery(item.id),
                      icon: Icon(isDiscoverySaved ? Icons.star_rounded : Icons.star_border_rounded, size: 18),
                      label: Text(state.tr('saveDiscovery')),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _addNoteForItem(context, state),
                      icon: const Icon(Icons.note_add_outlined, size: 18),
                      label: Text(state.tr('addNote')),
                    ),
                  ],
                ),

                const SizedBox(height: 20),
                _SectionCard(
                  icon: Icons.location_on_outlined,
                  title: state.tr('origin'),
                  body: '${item.origin} (${item.zone})',
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  icon: Icons.description_outlined,
                  title: state.tr('description'),
                  body: item.description,
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  icon: Icons.history_edu_outlined,
                  title: state.tr('history'),
                  body: item.historicalBackground,
                ),
                const SizedBox(height: 12),
                _SectionCard(
                  icon: Icons.auto_awesome_outlined,
                  title: state.tr('importance'),
                  body: item.culturalImportance,
                ),
                if (item.facts.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.lightbulb_outline_rounded, color: scheme.primary, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                state.tr('facts'),
                                style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          ...item.facts.map((fact) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(Icons.check_circle_outline_rounded, size: 16, color: scheme.primary),
                                    const SizedBox(width: 8),
                                    Expanded(child: Text(fact, style: const TextStyle(height: 1.4))),
                                  ],
                                ),
                              )),
                        ],
                      ),
                    ),
                  ),
                ],
                if (related.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    state.tr('related'),
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 210,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: related.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 12),
                      itemBuilder: (context, i) => SizedBox(
                        width: 170,
                        child: HeritageCard(item: related[i], compact: true),
                      ),
                    ),
                  ),
                ],
              ]),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: scheme.primary, size: 20),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
            const SizedBox(height: 8),
            Text(body, style: const TextStyle(height: 1.48, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}
