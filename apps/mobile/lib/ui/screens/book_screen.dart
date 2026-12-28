import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../api/client.dart';
import '../../api/models.dart';
import '../../format.dart';
import '../../state/scope.dart';
import '../l10n.dart';
import '../widgets/common.dart';

/// Request a service or a consultation: pick a slot, give the address, send.
class BookScreen extends StatefulWidget {
  const BookScreen({super.key, required this.slug, required this.kind, this.serviceId});

  final String slug;
  final String kind;
  final int? serviceId;

  @override
  State<BookScreen> createState() => _BookScreenState();
}

class _BookScreenState extends State<BookScreen> {
  late Future<(ProviderDetail, List<Place>)> _data;
  ProviderDetail? _provider;
  Service? _service;

  int _quantity = 1;
  String? _category;
  String _mode = 'on_site';
  DateTime _start = DateTime.now();
  Future<List<SlotDay>>? _days;
  String? _slot;
  Future<Estimate>? _estimate;

  String? _district;
  final _address = TextEditingController();
  final _details = TextEditingController();
  final _description = TextEditingController();
  final _form = GlobalKey<FormState>();
  bool _sending = false;
  Map<String, String> _fieldErrors = const {};

  bool get _consultation => widget.kind == 'consultation';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data = _load();
  }

  @override
  void dispose() {
    _address.dispose();
    _details.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<(ProviderDetail, List<Place>)> _load() async {
    final api = context.api;
    final provider = await api.provider(widget.slug);
    final districts = provider.districts.isNotEmpty ? provider.districts : await api.districts(provider.city.slug);
    _provider = provider;
    _service = provider.services.where((s) => s.id == widget.serviceId).firstOrNull;
    _category ??= provider.categories.firstOrNull?.slug;
    if (provider.consultationMode == 'remote') _mode = 'remote';
    _loadSlots();
    // The title carries the professional's name.
    if (mounted) setState(() {});
    return (provider, districts);
  }

  String _isoDay(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  void _loadSlots() {
    _slot = null;
    _estimate = null;
    _days = context.api.availability(
      widget.slug,
      kind: widget.kind,
      serviceId: _service?.id,
      quantity: _quantity,
      start: _isoDay(_start),
    );
  }

  void _shift(int days) {
    final next = _start.add(Duration(days: days));
    final today = DateTime.now();
    setState(() {
      _start = next.isBefore(today) ? today : next;
      _loadSlots();
    });
  }

  Map<String, Object?> get _draft => {
    'provider': widget.slug,
    'kind': widget.kind,
    'service_id': _service?.id,
    'category': _consultation ? _category : null,
    'quantity': _quantity,
    'scheduled_start': _slot,
  };

  void _pick(String slot) {
    setState(() {
      _slot = slot;
      _estimate = context.api.estimate(_draft);
    });
  }

  /// The reference of the booking when it was made after all: on a bad connection the answer can get
  /// lost, and a second try then finds the time taken, by the customer's own booking.
  Future<String?> _alreadySent(ApiException e) async {
    if (e.code != 'network_error' && e.code != 'slot_unavailable') return null;
    final start = DateTime.parse(_slot!);
    try {
      final mine = await context.api.bookings().timeout(const Duration(seconds: 8));
      return mine.items
          .where((b) => b.counterpart.slug == widget.slug && b.scheduledStart.isAtSameMomentAs(start))
          .firstOrNull
          ?.reference;
    } on Exception {
      return null;
    }
  }

  Future<void> _submit() async {
    final l = context.l;
    if (_slot == null) {
      showMessage(context, l.bookPickSlot, error: true);
      return;
    }
    if (!_form.currentState!.validate()) return;
    setState(() {
      _sending = true;
      _fieldErrors = const {};
    });
    try {
      final booking = await context.api.createBooking({
        ..._draft,
        'district': _district,
        'address_line': _address.text.trim(),
        'address_details': _details.text.trim(),
        'description': _description.text.trim(),
        'consultation_mode': _consultation ? _mode : '',
      });
      if (mounted) context.pushReplacement('/bookings/${booking.reference}');
    } on ApiException catch (e) {
      final sent = await _alreadySent(e);
      if (!mounted) return;
      if (sent != null) return context.pushReplacement('/bookings/$sent');
      setState(() => _fieldErrors = e.fields);
      showMessage(context, errorMessage(l, e), error: true);
      if (e.code == 'slot_unavailable') setState(_loadSlots);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _provider == null
              ? ''
              : (_consultation ? l.bookConsultationTitle(_provider!.displayName) : l.bookTitle(_provider!.displayName)),
        ),
      ),
      body: AsyncBody(
        future: _data,
        onRetry: () => setState(() {
          _data = _load();
        }),
        builder: (context, data) {
          final (provider, districts) = data;
          if (!_consultation && _service == null || _consultation && !provider.acceptsConsultations) {
            return EmptyState(message: l.errorsNotFound);
          }
          return Form(
            key: _form,
            child: Readable(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
                children: [
                  _choiceSection(provider),
                  Section(title: l.bookSlot, child: _slots()),
                  Section(title: l.bookAddress, child: _addressFields(districts)),
                  Section(
                    title: l.bookDescription,
                    child: TextFormField(
                      controller: _description,
                      minLines: 3,
                      maxLines: 6,
                      maxLength: 2000,
                      decoration: InputDecoration(
                        helperText: l.bookDescriptionHint,
                        errorText: _fieldErrors['description'],
                      ),
                      validator: (v) => (v ?? '').trim().length < 10 ? l.appTooShort : null,
                    ),
                  ),
                  if (_estimate != null) Section(title: l.bookSummary, child: _summary()),
                  FilledButton(
                    onPressed: _sending ? null : _submit,
                    child: _sending
                        ? const SizedBox.square(
                            dimension: 20,
                            child: CircularProgressIndicator.adaptive(strokeWidth: 2),
                          )
                        : Text(l.bookSubmit),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l.bookPayLater,
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _choiceSection(ProviderDetail provider) {
    final l = context.l;
    final lang = context.lang;
    final s = _service;
    return Section(
      title: _consultation ? l.kindConsultation : l.bookService,
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (s != null) ...[
              Text(s.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(
                s.priceAmount == null
                    ? l.unitsOnQuote
                    : '${Fmt.mad(s.priceAmount, lang)} ${s.pricingUnit == 'fixed' ? '' : unitLabel(l, s.pricingUnit)}',
              ),
              if (s.hasQuantity) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(child: Text(s.pricingUnit == 'hourly' ? l.bookQuantityHours : l.bookQuantitySqm)),
                    IconButton.outlined(
                      tooltip: '−',
                      onPressed: _quantity > 1
                          ? () => setState(() {
                              _quantity--;
                              _loadSlots();
                            })
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    SizedBox(
                      width: 48,
                      child: Text('$_quantity', textAlign: TextAlign.center, style: const TextStyle(fontSize: 18)),
                    ),
                    IconButton.outlined(
                      tooltip: '+',
                      onPressed: _quantity < 500
                          ? () => setState(() {
                              _quantity++;
                              _loadSlots();
                            })
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ],
            ],
            if (_consultation) ...[
              Text(l.providerConsultationHint),
              const SizedBox(height: 12),
              ChoiceField<String>(
                label: l.bookCategory,
                value: _category,
                options: {for (final c in provider.categories) c.slug: c.name},
                onChanged: (v) => setState(() {
                  _category = v;
                  if (_slot != null) _estimate = context.api.estimate(_draft);
                }),
              ),
              if (provider.consultationMode == 'both') ...[
                const SizedBox(height: 12),
                Text(l.bookMode),
                const SizedBox(height: 6),
                Segments<String>(
                  options: {'on_site': l.bookOnSite, 'remote': l.bookRemote},
                  value: _mode,
                  onChanged: (v) => setState(() => _mode = v),
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _slots() {
    final l = context.l;
    final lang = context.lang;
    return FutureBuilder<List<SlotDay>>(
      future: _days,
      builder: (context, snapshot) {
        if (snapshot.hasError) return ErrorState(error: snapshot.error!, onRetry: () => setState(_loadSlots));
        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator.adaptive()),
          );
        }
        final days = snapshot.data!.where((d) => d.slots.isNotEmpty).toList();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (days.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: 12), child: Text(l.bookNoSlots)),
            for (final day in days) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 6),
                child: Text(Fmt.day(day.date, lang), style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: [
                  for (final slot in day.slots)
                    ChoiceChip(
                      label: Text(Fmt.time(DateTime.parse(slot), lang)),
                      selected: _slot == slot,
                      onSelected: (_) {
                        Haptics.select();
                        _pick(slot);
                      },
                    ),
                ],
              ),
            ],
            const SizedBox(height: 8),
            // Side by side when both fit, one under the other with large text.
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              children: [
                TextButton.icon(
                  onPressed: _start.isAfter(DateTime.now().add(const Duration(hours: 1))) ? () => _shift(-7) : null,
                  icon: const Icon(Icons.chevron_left),
                  label: Text(l.bookEarlier),
                ),
                TextButton.icon(
                  onPressed: () => _shift(7),
                  icon: const Icon(Icons.chevron_right),
                  label: Text(l.bookLater),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _addressFields(List<Place> districts) {
    final l = context.l;
    String? required(String? v) => (v ?? '').trim().isEmpty ? l.appRequired : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ChoiceField<String>(
          label: l.bookDistrict,
          errorText: _fieldErrors['district'],
          value: _district,
          options: {for (final d in districts) d.slug: d.name},
          onChanged: (v) => setState(() => _district = v),
          validator: required,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _address,
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.streetAddressLine1],
          decoration: InputDecoration(labelText: l.bookAddress, errorText: _fieldErrors['address_line']),
          validator: required,
        ),
        const SizedBox(height: 12),
        TextFormField(
          controller: _details,
          decoration: InputDecoration(labelText: '${l.bookAddressDetails} (${l.commonOptional})'),
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Icon(Icons.lock_outline, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                l.bookAddressPrivacy,
                style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _summary() {
    final l = context.l;
    final lang = context.lang;
    return FutureBuilder<Estimate>(
      future: _estimate,
      builder: (context, snapshot) {
        if (snapshot.hasError) return Text(errorMessage(l, snapshot.error!));
        if (!snapshot.hasData) return const LinearProgressIndicator();
        final e = snapshot.data!;
        return Panel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(e.title, style: const TextStyle(fontWeight: FontWeight.w700)),
              Text(Fmt.dateTime(DateTime.parse(_slot!), lang)),
              const Divider(height: 20),
              if (e.onQuote) ...[
                Text(l.bookOnQuote, style: const TextStyle(fontWeight: FontWeight.w600)),
                Text(l.bookOnQuoteHint),
              ] else ...[
                InfoRow(l.bookPrice, Fmt.mad(e.fees.baseAmount, lang)),
                InfoRow(l.bookFee, Fmt.mad(e.fees.customerFee, lang)),
                InfoRow(l.commonTotal, Fmt.mad(e.fees.totalAmount, lang), bold: true),
              ],
              if (e.fees.freeCancellationHours != null) ...[
                const SizedBox(height: 8),
                Text(l.bookFreeCancellation(e.fees.freeCancellationHours!), style: const TextStyle(fontSize: 13)),
              ],
            ],
          ),
        );
      },
    );
  }
}
