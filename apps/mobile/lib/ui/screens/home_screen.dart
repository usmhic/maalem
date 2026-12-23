import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import '../../format.dart';
import '../../state/scope.dart';
import '../../theme.dart';
import '../l10n.dart';
import '../widgets/common.dart';
import '../widgets/provider_tile.dart';

/// Home tab: search box, service categories and featured professionals.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Future<(List<Category>, List<Place>, Paged<ProviderCard>)> _data;
  final _search = TextEditingController();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data = _load();
  }

  Future<(List<Category>, List<Place>, Paged<ProviderCard>)> _load() async {
    final api = context.api;
    final results = await Future.wait<Object>([api.categories(), api.cities(), api.providers()]);
    return (results[0] as List<Category>, results[1] as List<Place>, results[2] as Paged<ProviderCard>);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _submit() {
    final q = _search.text.trim();
    context.push(Uri(path: '/pros', queryParameters: q.isEmpty ? null : {'q': q}).toString());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final session = context.session;
    return Scaffold(
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() {
            _data = _load();
          });
          await _data;
        },
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _Hero(controller: _search, onSubmit: _submit),
            ),
            SliverToBoxAdapter(
              child: AsyncBody(
                future: _data,
                onRetry: () => setState(() {
                  _data = _load();
                }),
                builder: (context, data) {
                  final (categories, cities, providers) = data;
                  return Readable(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 32),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Section(
                            title: l.homeCities,
                            child: Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: [
                                for (final c in cities)
                                  ActionChip(
                                    label: Text(c.name),
                                    onPressed: () => context.push('/pros?city=${c.slug}'),
                                  ),
                              ],
                            ),
                          ),
                          Section(
                            title: l.homeCategories,
                            child: _CategoryGrid(categories: categories),
                          ),
                          Section(
                            title: l.homeTopPros,
                            trailing: TextButton(onPressed: () => context.push('/pros'), child: Text(l.commonSeeAll)),
                            child: Column(
                              children: [
                                for (final p in providers.items.take(5))
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: ProviderTile(provider: p),
                                  ),
                              ],
                            ),
                          ),
                          Section(title: l.homeHow, child: const _HowItWorks()),
                          if (!(session.user?.isProvider ?? false)) const _BecomePro(),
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
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.controller, required this.onSubmit});

  final TextEditingController controller;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Container(
      decoration: const BoxDecoration(
        color: Brand.blue700,
        border: Border(bottom: BorderSide(color: Brand.rule400, width: 6)),
      ),
      child: SafeArea(
        bottom: false,
        child: Readable(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Image.asset('assets/brand/mark.png', width: 36, height: 36, excludeFromSemantics: true),
                    const SizedBox(width: 6),
                    Text(
                      l.appName,
                      style: const TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800),
                    ),
                    const Spacer(),
                    IconButton(
                      tooltip: l.navNotifications,
                      color: Colors.white,
                      onPressed: () => context.push('/notifications'),
                      icon: const Icon(Icons.notifications_none),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  l.homeTitle,
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800, height: 1.2),
                ),
                const SizedBox(height: 8),
                Text(l.homeSubtitle, style: const TextStyle(color: Brand.blue100)),
                const SizedBox(height: 16),
                TextField(
                  controller: controller,
                  textInputAction: TextInputAction.search,
                  onSubmitted: (_) => onSubmit(),
                  decoration: InputDecoration(
                    hintText: l.homeSearchPlaceholder,
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      tooltip: l.homeSearchButton,
                      icon: const Icon(Icons.arrow_forward),
                      onPressed: onSubmit,
                    ),
                    border: const OutlineInputBorder(
                      borderRadius: BorderRadius.all(Radius.circular(14)),
                      borderSide: BorderSide.none,
                    ),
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

class _CategoryGrid extends StatelessWidget {
  const _CategoryGrid({required this.categories});

  final List<Category> categories;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 110).floor().clamp(3, 6);
        return GridView.count(
          crossAxisCount: columns,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 1.05,
          children: [
            for (final c in categories)
              Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => context.push('/pros?category=${c.slug}'),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(categoryIcon(c.icon), size: 28, color: Theme.of(context).colorScheme.primary),
                        const SizedBox(height: 6),
                        Text(
                          c.name,
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          // A tight line height keeps two lines of Arabic inside the tile.
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            height: 1.35,
                            letterSpacing: -0.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _HowItWorks extends StatelessWidget {
  const _HowItWorks();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final steps = [
      (Icons.edit_note, l.homeStep1, l.homeStep1Text),
      (Icons.compare_arrows, l.homeStep2, l.homeStep2Text),
      (Icons.verified_user_outlined, l.homeStep3, l.homeStep3Text),
    ];
    return Column(
      children: [
        for (final (icon, title, text) in steps)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Panel(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(backgroundColor: Brand.blue100, foregroundColor: Brand.blue900, child: Icon(icon)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
                        const SizedBox(height: 2),
                        Text(text),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _BecomePro extends StatelessWidget {
  const _BecomePro();

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Panel(
      color: Brand.amber100,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.homeBecomePro,
            style: const TextStyle(fontWeight: FontWeight.w800, color: Brand.ink900, fontSize: 16),
          ),
          const SizedBox(height: 4),
          Text(l.homeBecomeProText, style: const TextStyle(color: Brand.ink700)),
          const SizedBox(height: 12),
          FilledButton(onPressed: () => context.push('/pro/onboarding'), child: Text(l.homeBecomeProCta)),
        ],
      ),
    );
  }
}
