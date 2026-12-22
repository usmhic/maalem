import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../state/scope.dart';
import '../l10n.dart';
import '../widgets/common.dart';
import '../widgets/provider_tile.dart';

/// Search for professionals by text, city, category and district, with sorting and filters.
/// Without a city the search covers the whole country; districts come with a city.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, this.initialQuery, this.initialCity, this.initialCategory});

  final String? initialQuery;
  final String? initialCity;
  final String? initialCategory;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  late final _query = TextEditingController(text: widget.initialQuery);
  late String? _category = widget.initialCategory;
  late String? _city = widget.initialCity;
  String? _district;
  String _sort = 'recommended';
  bool _consultations = false;
  bool _verified = false;

  List<Category> _categories = const [];
  List<Place> _cities = const [];
  List<Place> _districts = const [];

  final _items = <ProviderCard>[];
  int _count = 0;
  int _page = 0;
  bool _loading = false;
  Object? _error;
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      if (_scroll.position.extentAfter < 400) _loadMore();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadFilters();
      _reload();
    });
  }

  @override
  void dispose() {
    _query.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _loadFilters() async {
    final api = context.api;
    try {
      final city = _city;
      final results = await Future.wait<Object>([
        api.categories(),
        api.cities(),
        if (city != null) api.districts(city),
      ]);
      if (!mounted) return;
      setState(() {
        _categories = results[0] as List<Category>;
        _cities = results[1] as List<Place>;
        if (results.length > 2) _districts = results[2] as List<Place>;
      });
    } on Exception {
      // Filters are optional; the list still works without them.
    }
  }

  Future<void> _reload() async {
    setState(() {
      _items.clear();
      _count = 0;
      _page = 0;
      _error = null;
    });
    await _loadMore();
  }

  Future<void> _loadMore() async {
    if (_loading || (_page > 0 && _items.length >= _count)) return;
    setState(() => _loading = true);
    try {
      final page = await context.api.providers(
        q: _query.text.trim(),
        city: _city,
        category: _category,
        district: _district,
        sort: _sort,
        consultations: _consultations,
        verified: _verified,
        page: _page + 1,
      );
      if (!mounted) return;
      setState(() {
        _page += 1;
        _count = page.count;
        _items.addAll(page.items);
      });
    } on Exception catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _openFilters() async {
    final l = context.l;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) {
          void update(VoidCallback change) {
            setSheet(change);
            setState(() {});
          }

          return SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<String?>(
                    initialValue: _city,
                    decoration: InputDecoration(labelText: l.searchCity),
                    items: [
                      DropdownMenuItem(value: null, child: Text(l.searchAllCities)),
                      for (final c in _cities) DropdownMenuItem(value: c.slug, child: Text(c.name)),
                    ],
                    onChanged: (v) async {
                      update(() {
                        _city = v;
                        _district = null;
                        _districts = const [];
                      });
                      if (v == null) return;
                      final districts = await context.api.districts(v);
                      if (_city == v) update(() => _districts = districts);
                    },
                  ),
                  if (_districts.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      key: ValueKey(_city),
                      initialValue: _district,
                      decoration: InputDecoration(labelText: l.searchDistrict),
                      items: [
                        DropdownMenuItem(value: null, child: Text(l.searchAllDistricts)),
                        for (final d in _districts) DropdownMenuItem(value: d.slug, child: Text(d.name)),
                      ],
                      onChanged: (v) => update(() => _district = v),
                    ),
                  ],
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: _sort,
                    decoration: InputDecoration(labelText: l.searchSort),
                    items: [
                      DropdownMenuItem(value: 'recommended', child: Text(l.searchSortRecommended)),
                      DropdownMenuItem(value: 'rating', child: Text(l.searchSortRating)),
                      DropdownMenuItem(value: 'price', child: Text(l.searchSortPrice)),
                      DropdownMenuItem(value: 'reviews', child: Text(l.searchSortReviews)),
                      DropdownMenuItem(value: 'newest', child: Text(l.searchSortNewest)),
                    ],
                    onChanged: (v) => update(() => _sort = v ?? 'recommended'),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.searchConsultations),
                    value: _consultations,
                    onChanged: (v) => update(() => _consultations = v),
                  ),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(l.searchVerified),
                    value: _verified,
                    onChanged: (v) => update(() => _verified = v),
                  ),
                  const SizedBox(height: 8),
                  FilledButton(
                    onPressed: () {
                      Navigator.pop(context);
                      _reload();
                    },
                    child: Text(l.searchApply),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  int get _activeFilters =>
      [_district != null, _sort != 'recommended', _consultations, _verified].where((x) => x).length;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: Text(l.searchTitle),
        actions: [
          IconButton(
            tooltip: l.searchApply,
            onPressed: _openFilters,
            icon: Badge(
              isLabelVisible: _activeFilters > 0,
              label: Text('$_activeFilters'),
              child: const Icon(Icons.tune),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _reload,
        child: Readable(
          child: CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: TextField(
                    controller: _query,
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _reload(),
                    decoration: InputDecoration(
                      hintText: l.homeSearchPlaceholder,
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.text.isEmpty
                          ? null
                          : IconButton(
                              icon: const Icon(Icons.clear),
                              tooltip: l.commonCancel,
                              onPressed: () {
                                _query.clear();
                                _reload();
                              },
                            ),
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 52,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    children: [
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: ChoiceChip(
                          label: Text(l.searchAllCategories),
                          selected: _category == null,
                          onSelected: (_) {
                            setState(() => _category = null);
                            _reload();
                          },
                        ),
                      ),
                      for (final c in _categories)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(end: 6),
                          child: ChoiceChip(
                            label: Text(c.name),
                            selected: _category == c.slug,
                            onSelected: (_) {
                              setState(() => _category = c.slug);
                              _reload();
                            },
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              if (_page > 0)
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  sliver: SliverToBoxAdapter(
                    child: Text(l.searchResults(_count), style: Theme.of(context).textTheme.labelLarge),
                  ),
                ),
              if (_error != null && _items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: ErrorState(error: _error!, onRetry: _reload),
                )
              else if (_page > 0 && _items.isEmpty)
                SliverFillRemaining(
                  hasScrollBody: false,
                  child: EmptyState(message: l.searchEmpty, icon: Icons.person_search_outlined),
                )
              else
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                  sliver: SliverList.separated(
                    itemCount: _items.length + (_loading ? 1 : 0),
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, i) => i < _items.length
                        ? ProviderTile(provider: _items[i])
                        : const Center(
                            child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
                          ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
