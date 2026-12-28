import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../state/scope.dart';
import '../l10n.dart';
import '../layout.dart';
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

  Map<String?, String> _cityOptions(AppLocalizations l) => {
    null: l.searchAllCities,
    for (final c in _cities) c.slug: c.name,
  };

  void _setCity(String? city) {
    _city = city;
    _district = null;
    _districts = const [];
  }

  /// The districts to offer for [city]; none when they can't be loaded, as they only narrow the search.
  Future<List<Place>> _loadDistricts(String? city) async {
    if (city == null) return const [];
    try {
      return await context.api.districts(city);
    } on Exception {
      return const [];
    }
  }

  /// The city is what people change most, so it has its own button next to the trades.
  Future<void> _pickCity() async {
    final l = context.l;
    final choice = await choose<String?>(context, title: l.searchCity, options: _cityOptions(l), value: _city);
    if (choice == null || !mounted || choice.$1 == _city) return;
    final city = choice.$1;
    setState(() => _setCity(city));
    final results = _reload();
    final districts = await _loadDistricts(city);
    if (mounted && _city == city) setState(() => _districts = districts);
    await results;
  }

  Future<void> _openFilters() async {
    final l = context.l;
    await openSheet<void>(
      context,
      (context) => StatefulBuilder(
        builder: (context, setSheet) {
          void update(VoidCallback change) {
            setSheet(change);
            setState(() {});
          }

          return SheetFrame(
            children: [
              ChoiceField<String?>(
                label: l.searchCity,
                value: _city,
                options: _cityOptions(l),
                onChanged: (v) async {
                  update(() => _setCity(v));
                  final districts = await _loadDistricts(v);
                  if (mounted && _city == v) update(() => _districts = districts);
                },
              ),
              if (_districts.isNotEmpty)
                ChoiceField<String?>(
                  label: l.searchDistrict,
                  value: _district,
                  options: {null: l.searchAllDistricts, for (final d in _districts) d.slug: d.name},
                  onChanged: (v) => update(() => _district = v),
                ),
              ChoiceField<String>(
                label: l.searchSort,
                value: _sort,
                options: {
                  'recommended': l.searchSortRecommended,
                  'rating': l.searchSortRating,
                  'price': l.searchSortPrice,
                  'reviews': l.searchSortReviews,
                  'newest': l.searchSortNewest,
                },
                onChanged: (v) => update(() => _sort = v),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l.searchConsultations),
                value: _consultations,
                onChanged: (v) => update(() => _consultations = v),
              ),
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                title: Text(l.searchVerified),
                value: _verified,
                onChanged: (v) => update(() => _verified = v),
              ),
              FilledButton(
                onPressed: () {
                  Navigator.pop(context);
                  _reload();
                },
                child: Text(l.searchApply),
              ),
            ],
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
      body: RefreshIndicator.adaptive(
        onRefresh: _reload,
        child: Readable(
          wide: true,
          child: CustomScrollView(
            controller: _scroll,
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: SearchField(
                    controller: _query,
                    hint: l.homeSearchPlaceholder,
                    onSubmit: _reload,
                    onClear: _reload,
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
                        child: ActionChip(
                          avatar: const Icon(Icons.place_outlined),
                          label: Text(_cityOptions(l)[_city] ?? l.searchCity),
                          onPressed: _pickCity,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsetsDirectional.only(end: 6),
                        child: ChoiceChip(
                          label: Text(l.searchAllCategories),
                          selected: _category == null,
                          onSelected: (_) {
                            Haptics.select();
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
                              Haptics.select();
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
                  sliver: SliverLayoutBuilder(
                    builder: (context, constraints) {
                      final columns = Layout.columns(constraints.crossAxisExtent);
                      final lines = CardRow.lines(_items.length, columns);
                      return SliverList.separated(
                        itemCount: lines + (_loading ? 1 : 0),
                        separatorBuilder: (_, _) => const SizedBox(height: Layout.gap),
                        itemBuilder: (context, line) => line < lines
                            ? CardRow(
                                columns: columns,
                                children: [
                                  for (final p in _items.skip(line * columns).take(columns)) ProviderTile(provider: p),
                                ],
                              )
                            : const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(16),
                                  child: CircularProgressIndicator.adaptive(),
                                ),
                              ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
