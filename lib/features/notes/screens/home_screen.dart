import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/providers/settings_provider.dart';
import '../models/note.dart';
import '../providers/notes_provider.dart';
import '../widgets/app_drawer.dart';
import '../widgets/notes_grid.dart';
import '../widgets/notes_list.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _searchController = TextEditingController();
  bool _searchActive = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(notesProvider.notifier).loadNotes();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _toggleSearch() {
    setState(() {
      _searchActive = !_searchActive;
      if (!_searchActive) {
        _searchController.clear();
        ref.read(notesProvider.notifier).setSearchQuery('');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final notesState = ref.watch(notesProvider);
    final settingsAsync = ref.watch(settingsProvider);
    final viewType = settingsAsync.valueOrNull?.viewType ?? 'grid';
    final notes = notesState.filteredNotes;
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      drawer: const AppDrawer(),
      body: NestedScrollView(
        headerSliverBuilder: (context, innerBoxIsScrolled) => [
          SliverAppBar(
            floating: true,
            snap: true,
            pinned: false,
            titleSpacing: 0,
            leading: Builder(
              builder: (ctx) => IconButton(
                icon: const Icon(Icons.menu),
                onPressed: () => Scaffold.of(ctx).openDrawer(),
              ),
            ),
            title: _searchActive
                ? Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: TextField(
                      controller: _searchController,
                      autofocus: true,
                      decoration: const InputDecoration(
                        hintText: 'Search notes…',
                      ),
                      onChanged: (v) =>
                          ref.read(notesProvider.notifier).setSearchQuery(v),
                    ),
                  )
                : const Text('Obsidian Viewer'),
            actions: [
              // Search toggle
              IconButton(
                icon: Icon(_searchActive ? Icons.close : Icons.search),
                onPressed: _toggleSearch,
              ),
              // View toggle
              IconButton(
                icon: Icon(
                  viewType == 'grid'
                      ? Icons.view_list_outlined
                      : Icons.grid_view_outlined,
                ),
                tooltip: viewType == 'grid' ? 'List view' : 'Grid view',
                onPressed: () {
                  ref
                      .read(settingsProvider.notifier)
                      .setViewType(viewType == 'grid' ? 'list' : 'grid');
                },
              ),
              // Sort
              _SortButton(),
              // Settings
              IconButton(
                icon: const Icon(Icons.settings_outlined),
                onPressed: () => context.push('/settings'),
              ),
            ],
          ),
        ],
        body: _buildBody(context, notesState, notes, viewType, colorScheme),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    NotesState notesState,
    List<Note> notes,
    String viewType,
    ColorScheme colorScheme,
  ) {
    if (notesState.isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (notesState.error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, size: 48, color: colorScheme.error),
              const SizedBox(height: 12),
              Text(
                'Could not load notes.\n${notesState.error}',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: () => ref.read(notesProvider.notifier).loadNotes(),
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (notes.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.note_outlined, size: 64, color: colorScheme.outline),
            const SizedBox(height: 16),
            Text(
              notesState.searchQuery.isNotEmpty
                  ? 'No notes match your search.'
                  : 'No notes found in this folder.',
              style: TextStyle(
                color: colorScheme.onSurface.withValues(alpha: 0.55),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => ref.read(notesProvider.notifier).loadNotes(),
      child: viewType == 'grid'
          ? NotesGrid(notes: notes)
          : NotesList(notes: notes),
    );
  }
}

class _SortButton extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sortOrder = ref.watch(notesProvider.select((s) => s.sortOrder));

    return PopupMenuButton<SortOrder>(
      icon: const Icon(Icons.sort),
      tooltip: 'Sort',
      onSelected: (order) =>
          ref.read(notesProvider.notifier).setSortOrder(order),
      itemBuilder: (_) => [
        _sortItem(SortOrder.dateNewest, 'Newest first', sortOrder),
        _sortItem(SortOrder.dateOldest, 'Oldest first', sortOrder),
        _sortItem(SortOrder.titleAsc, 'Title A→Z', sortOrder),
        _sortItem(SortOrder.titleDesc, 'Title Z→A', sortOrder),
      ],
    );
  }

  PopupMenuItem<SortOrder> _sortItem(
    SortOrder value,
    String label,
    SortOrder current,
  ) {
    return PopupMenuItem(
      value: value,
      child: Row(
        children: [
          if (current == value)
            const Icon(Icons.check, size: 18)
          else
            const SizedBox(width: 18),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}
