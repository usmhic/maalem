import 'package:material_ui/material_ui.dart';

import '../../api/models.dart';
import 'common.dart';

/// An infinitely scrolling list over a paginated API endpoint.
class PagedList<T> extends StatefulWidget {
  const PagedList({
    super.key,
    required this.load,
    required this.itemBuilder,
    required this.empty,
    this.header,
    this.padding = const EdgeInsets.fromLTRB(16, 8, 16, 24),
  });

  final Future<Paged<T>> Function(int page) load;
  final Widget Function(BuildContext context, T item) itemBuilder;
  final Widget empty;
  final Widget? header;
  final EdgeInsets padding;

  @override
  State<PagedList<T>> createState() => PagedListState<T>();
}

class PagedListState<T> extends State<PagedList<T>> {
  final _items = <T>[];
  int _count = 0;
  int _page = 0;
  bool _loading = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _more();
  }

  /// Reload from the first page (pull to refresh, after an action).
  Future<void> reload() async {
    setState(() {
      _items.clear();
      _page = 0;
      _count = 0;
      _error = null;
    });
    await _more();
  }

  Future<void> _more() async {
    if (_loading || (_page > 0 && _items.length >= _count)) return;
    setState(() => _loading = true);
    try {
      final page = await widget.load(_page + 1);
      if (!mounted) return;
      setState(() {
        _page++;
        _count = page.count;
        _items.addAll(page.items);
      });
    } on Exception catch (e) {
      if (mounted) setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final Widget body;
    if (_error != null && _items.isEmpty) {
      body = ListView(
        children: [
          const SizedBox(height: 40),
          ErrorState(error: _error!, onRetry: reload),
        ],
      );
    } else if (_page > 0 && _items.isEmpty) {
      body = ListView(children: [?widget.header, widget.empty]);
    } else {
      final hasHeader = widget.header != null;
      body = NotificationListener<ScrollNotification>(
        onNotification: (n) {
          if (n.metrics.extentAfter < 300) _more();
          return false;
        },
        child: ListView.separated(
          padding: widget.padding,
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: _items.length + (hasHeader ? 1 : 0) + (_loading ? 1 : 0),
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, i) {
            if (hasHeader && i == 0) return widget.header!;
            final index = i - (hasHeader ? 1 : 0);
            if (index >= _items.length) {
              return const Center(
                child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator.adaptive()),
              );
            }
            return widget.itemBuilder(context, _items[index]);
          },
        ),
      );
    }
    return RefreshIndicator.adaptive(
      onRefresh: reload,
      child: Readable(child: body),
    );
  }
}
