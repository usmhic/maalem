import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';
import '../../../format.dart';
import '../../../state/scope.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';

/// The professional's services: add, edit, hide and remove.
class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  late Future<(List<Service>, List<Category>)> _data;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data = _load();
  }

  /// Services, and the categories of the profile (a service must use one of them).
  Future<(List<Service>, List<Category>)> _load() async {
    final api = context.api;
    final results = await Future.wait([api.myServices(), api.myProfile()]);
    return (results[0] as List<Service>, (results[1] as ProviderDetail).categories);
  }

  Future<void> _reload() async {
    final next = _load();
    setState(() => _data = next);
    await next;
  }

  Future<void> _edit(List<Category> categories, [Service? service]) async {
    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) => _ServiceForm(categories: categories, service: service),
    );
    if (saved == true) await _reload();
  }

  Future<void> _delete(Service service) async {
    final l = context.l;
    if (!await confirm(
      context,
      title: l.commonDelete,
      message: service.title,
      confirmLabel: l.commonDelete,
      danger: true,
    )) {
      return;
    }
    if (mounted && await runAction(context, () => context.api.deleteService(service.id))) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return FutureBuilder(
      future: _data,
      builder: (context, snapshot) => Scaffold(
        appBar: AppBar(title: Text(l.proServices)),
        floatingActionButton: snapshot.hasData
            ? FloatingActionButton.extended(
                onPressed: () => _edit(snapshot.data!.$2),
                icon: const Icon(Icons.add),
                label: Text(l.proAddService),
              )
            : null,
        body: AsyncBody(
          future: _data,
          onRetry: _reload,
          builder: (context, data) {
            final (services, categories) = data;
            return RefreshIndicator(
              onRefresh: _reload,
              child: Readable(
                child: services.isEmpty
                    ? ListView(
                        children: [EmptyState(message: l.proAreaNoServices, icon: Icons.design_services_outlined)],
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 96),
                        itemCount: services.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, i) => _ServiceCard(
                          service: services[i],
                          onEdit: () => _edit(categories, services[i]),
                          onDelete: () => _delete(services[i]),
                        ),
                      ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({required this.service, required this.onEdit, required this.onDelete});

  final Service service;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = service;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    final price = s.pricingUnit == 'on_quote'
        ? l.unitsOnQuote
        : '${Fmt.mad(s.priceAmount, context.lang)} · ${unitLabel(l, s.pricingUnit)}';
    return Card(
      child: ListTile(
        contentPadding: const EdgeInsetsDirectional.only(start: 16, end: 4, top: 6, bottom: 6),
        title: Text(s.title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${s.category.name} · ${s.durationMinutes} ${l.proAreaMinutesShort}'),
            Text(price, style: const TextStyle(fontWeight: FontWeight.w600)),
            if (!s.isActive)
              Text(
                l.proHidden,
                style: TextStyle(color: muted, fontStyle: FontStyle.italic),
              ),
          ],
        ),
        onTap: onEdit,
        trailing: IconButton(tooltip: l.commonDelete, onPressed: onDelete, icon: const Icon(Icons.delete_outline)),
      ),
    );
  }
}

class _ServiceForm extends StatefulWidget {
  const _ServiceForm({required this.categories, this.service});

  final List<Category> categories;
  final Service? service;

  @override
  State<_ServiceForm> createState() => _ServiceFormState();
}

class _ServiceFormState extends State<_ServiceForm> {
  late final _title = TextEditingController(text: widget.service?.title);
  late final _description = TextEditingController(text: widget.service?.description);
  late final _price = TextEditingController(text: Fmt.madInput(widget.service?.priceAmount));
  late final _duration = TextEditingController(text: '${widget.service?.durationMinutes ?? 60}');
  late String? _category =
      widget.service?.category.slug ?? (widget.categories.isEmpty ? null : widget.categories.first.slug);
  late String _unit = widget.service?.pricingUnit ?? 'fixed';
  late bool _active = widget.service?.isActive ?? true;
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_title, _description, _price, _duration]) {
      c.dispose();
    }
    super.dispose();
  }

  bool get _valid {
    if (_title.text.trim().length < 3 || _category == null) return false;
    final duration = int.tryParse(_duration.text);
    if (duration == null || duration < 15 || duration > 720) return false;
    if (_unit == 'on_quote') return true;
    final price = Fmt.parseMad(_price.text);
    return price != null && price > 0;
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    final body = <String, Object?>{
      'title': _title.text.trim(),
      'description': _description.text.trim(),
      'pricing_unit': _unit,
      'price_amount': _unit == 'on_quote' ? null : Fmt.parseMad(_price.text),
      'estimated_duration_minutes': int.parse(_duration.text),
      'is_active': _active,
    };
    final api = context.api;
    final ok = await runAction(context, () async {
      if (widget.service == null) {
        await api.createService({...body, 'category': _category});
      } else {
        await api.updateService(widget.service!.id, body);
      }
    });
    if (!mounted) return;
    setState(() => _busy = false);
    if (ok) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final editing = widget.service != null;
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 0, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(editing ? l.commonEdit : l.proAddService, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: InputDecoration(labelText: l.bookCategory),
              items: [for (final c in widget.categories) DropdownMenuItem(value: c.slug, child: Text(c.name))],
              // The category of an existing service cannot be changed.
              onChanged: editing ? null : (v) => setState(() => _category = v),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _title,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(labelText: l.proServiceTitle),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _description,
              minLines: 2,
              maxLines: 5,
              decoration: InputDecoration(labelText: l.proServiceDescription),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              initialValue: _unit,
              decoration: InputDecoration(labelText: l.proPricingUnit),
              items: [
                for (final unit in const ['fixed', 'hourly', 'per_sqm', 'on_quote'])
                  DropdownMenuItem(value: unit, child: Text(unitLabel(l, unit))),
              ],
              onChanged: (v) => setState(() => _unit = v ?? _unit),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (_unit != 'on_quote') ...[
                  Expanded(
                    child: TextField(
                      controller: _price,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      onChanged: (_) => setState(() {}),
                      decoration: InputDecoration(labelText: l.proPrice, suffixText: 'MAD'),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
                Expanded(
                  child: TextField(
                    controller: _duration,
                    keyboardType: TextInputType.number,
                    onChanged: (_) => setState(() {}),
                    decoration: InputDecoration(labelText: l.proDuration, suffixText: l.proAreaMinutesShort),
                  ),
                ),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _active,
              onChanged: (v) => setState(() => _active = v),
              title: Text(l.proActive),
            ),
            const SizedBox(height: 8),
            FilledButton(onPressed: _busy || !_valid ? null : _save, child: Text(l.commonSave)),
          ],
        ),
      ),
    );
  }
}
