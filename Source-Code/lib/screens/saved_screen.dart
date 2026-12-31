import 'package:material_ui/material_ui.dart';

import '../models/heritage_item.dart';
import '../providers/app_state.dart';
import '../routes/app_routes.dart';
import '../widgets/heritage_card.dart';
import '../widgets/heritage_image.dart';
import '../widgets/state_views.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  Future<void> _showNoteDialog(BuildContext context, AppState state, {HeritageNote? existing}) async {
    final titleCtrl = TextEditingController(text: existing?.title ?? '');
    final bodyCtrl = TextEditingController(text: existing?.body ?? '');
    final formKey = GlobalKey<FormState>();

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existing == null ? state.tr('addNote') : 'Edit Note'),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Title'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a title' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: bodyCtrl,
                maxLines: 4,
                decoration: const InputDecoration(labelText: 'Description / Study Note'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter note details' : null,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(state.tr('cancel'))),
          FilledButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              await state.addOrUpdateNote(
                id: existing?.id,
                itemId: existing?.itemId ?? 'general',
                title: titleCtrl.text,
                body: bodyCtrl.text,
              );
              if (ctx.mounted) Navigator.pop(ctx);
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
    final savedPhotos = state.savedPhotoIds
        .map(state.repository.findById)
        .whereType<HeritageItem>()
        .toList();
    final savedDiscoveries = state.savedDiscoveryIds
        .map(state.repository.findById)
        .whereType<HeritageItem>()
        .toList();

    return DefaultTabController(
      length: 3,
      child: Column(
        children: [
          TabBar(
            tabs: [
              Tab(text: '${state.tr('tabPhotos')} (${savedPhotos.length})'),
              Tab(text: '${state.tr('tabDiscoveries')} (${savedDiscoveries.length})'),
              Tab(text: '${state.tr('tabNotes')} (${state.notes.length})'),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                // Tab 1: Saved Photos
                savedPhotos.isEmpty
                    ? EmptyStateView(
                        icon: Icons.bookmark_border_rounded,
                        title: state.tr('tabPhotos'),
                        message: state.tr('emptySavedPhotos'),
                        actionLabel: state.tr('navExplorer'),
                        onAction: () => state.setTab(1),
                      )
                    : GridView.builder(
                        padding: const EdgeInsets.all(16),
                        gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 230,
                          mainAxisSpacing: 12,
                          crossAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                        itemCount: savedPhotos.length,
                        itemBuilder: (context, i) => HeritageCard(item: savedPhotos[i]),
                      ),

                // Tab 2: Saved Daily Discoveries
                savedDiscoveries.isEmpty
                    ? EmptyStateView(
                        icon: Icons.star_border_rounded,
                        title: state.tr('tabDiscoveries'),
                        message: state.tr('emptySavedDiscoveries'),
                        actionLabel: state.tr('navHome'),
                        onAction: () => state.setTab(0),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: savedDiscoveries.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final item = savedDiscoveries[i];
                          return Card(
                            child: ListTile(
                              leading: HeritageImage(
                                assetPath: item.imagePath,
                                width: 56,
                                height: 56,
                                cacheWidth: 200,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                              subtitle: Text(item.origin, maxLines: 1, overflow: TextOverflow.ellipsis),
                              trailing: IconButton(
                                tooltip: 'Remove',
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () => state.toggleSaveDiscovery(item.id),
                              ),
                              onTap: () => Navigator.of(context).pushNamed(AppRoutes.photoDetail, arguments: item),
                            ),
                          );
                        },
                      ),

                // Tab 3: Study Notes
                Scaffold(
                  backgroundColor: Colors.transparent,
                  floatingActionButton: FloatingActionButton.extended(
                    onPressed: () => _showNoteDialog(context, state),
                    icon: const Icon(Icons.note_add_rounded),
                    label: Text(state.tr('addNote')),
                  ),
                  body: state.notes.isEmpty
                      ? EmptyStateView(
                          icon: Icons.note_alt_outlined,
                          title: state.tr('tabNotes'),
                          message: state.tr('emptySavedNotes'),
                          actionLabel: state.tr('addNote'),
                          onAction: () => _showNoteDialog(context, state),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
                          itemCount: state.notes.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 10),
                          itemBuilder: (context, i) {
                            final note = state.notes[i];
                            return Card(
                              child: ListTile(
                                title: Text(note.title, style: const TextStyle(fontWeight: FontWeight.w800)),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(note.body),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Edit',
                                      icon: const Icon(Icons.edit_outlined),
                                      onPressed: () => _showNoteDialog(context, state, existing: note),
                                    ),
                                    IconButton(
                                      tooltip: 'Delete',
                                      icon: const Icon(Icons.delete_outline_rounded),
                                      onPressed: () => state.deleteNote(note.id),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
