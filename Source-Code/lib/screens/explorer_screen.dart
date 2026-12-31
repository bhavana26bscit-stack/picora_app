import 'package:material_ui/material_ui.dart';

import '../core/app_constants.dart';
import '../providers/app_state.dart';
import '../widgets/heritage_card.dart';
import '../widgets/state_views.dart';

class ExplorerScreen extends StatefulWidget {
  const ExplorerScreen({super.key});

  @override
  State<ExplorerScreen> createState() => _ExplorerScreenState();
}

class _ExplorerScreenState extends State<ExplorerScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _category = 'All';
  String _region = 'All Regions';
  bool _sortAlpha = false;
  String? _lastPreset;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _clearAll() {
    _searchController.clear();
    setState(() {
      _query = '';
      _category = 'All';
      _region = 'All Regions';
      _sortAlpha = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    if (state.explorerCategoryFilter != _lastPreset && state.explorerCategoryFilter != 'All') {
      _lastPreset = state.explorerCategoryFilter;
      _category = state.explorerCategoryFilter;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        state.clearExplorerCategoryPreset();
        _lastPreset = null;
      });
    }

    final results = state.repository.filter(
      query: _query,
      category: _category,
      region: _region,
      sortAlpha: _sortAlpha,
    );
    final scheme = Theme.of(context).colorScheme;
    final hasFilters = _query.isNotEmpty || _category != 'All' || _region != 'All Regions' || _sortAlpha;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
          child: TextField(
            controller: _searchController,
            onChanged: (v) => setState(() => _query = v),
            textInputAction: TextInputAction.search,
            decoration: InputDecoration(
              hintText: state.tr('searchHint'),
              prefixIcon: const Icon(Icons.search_rounded),
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                      icon: const Icon(Icons.close_rounded),
                    )
                  : null,
            ),
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: AppConstants.categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final cat = AppConstants.categories[index];
              final selected = cat == _category;
              return ChoiceChip(
                label: Text(cat),
                selected: selected,
                onSelected: (_) => setState(() => _category = cat),
                selectedColor: scheme.primary.withValues(alpha: 0.16),
                labelStyle: TextStyle(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                  color: selected ? scheme.primary : scheme.onSurface,
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardTheme.color,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _region,
                      items: AppConstants.regions
                          .map((r) => DropdownMenuItem<String>(value: r, child: Text(r, style: const TextStyle(fontSize: 13))))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _region = v);
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('A–Z'),
                selected: _sortAlpha,
                onSelected: (v) => setState(() => _sortAlpha = v),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${results.length} ${results.length == 1 ? 'photograph' : 'photographs'}',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: scheme.onSurfaceVariant),
              ),
              if (hasFilters)
                TextButton.icon(
                  onPressed: _clearAll,
                  icon: const Icon(Icons.filter_alt_off_outlined, size: 16),
                  label: Text(state.tr('clearFilters')),
                ),
            ],
          ),
        ),
        Expanded(
          child: results.isEmpty
              ? EmptyStateView(
                  icon: Icons.search_off_rounded,
                  title: state.tr('noResults'),
                  message: 'Try a different keyword, category, or region filter.',
                  actionLabel: state.tr('clearFilters'),
                  onAction: _clearAll,
                )
              : GridView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 24),
                  gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 230,
                    mainAxisSpacing: 12,
                    crossAxisSpacing: 12,
                    childAspectRatio: 0.78,
                  ),
                  itemCount: results.length,
                  itemBuilder: (context, index) => HeritageCard(item: results[index]),
                ),
        ),
      ],
    );
  }
}
