import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../api/models.dart';
import '../../../state/scope.dart';
import '../../../theme.dart';
import '../../l10n.dart';
import '../../widgets/common.dart';
import 'profile_form.dart';

/// The professional's public profile, pictures and payout account.
class ProProfileScreen extends StatefulWidget {
  const ProProfileScreen({super.key});

  @override
  State<ProProfileScreen> createState() => _ProProfileScreenState();
}

typedef _ProfileData = (ProviderDetail, List<Category>, List<Place>);

class _ProProfileScreenState extends State<ProProfileScreen> {
  late Future<_ProfileData> _data;
  ProfileDraft? _draft;
  ProviderDetail? _profile;
  final _holder = TextEditingController();
  final _rib = TextEditingController();
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _data = _load();
  }

  @override
  void dispose() {
    _draft?.dispose();
    _holder.dispose();
    _rib.dispose();
    super.dispose();
  }

  Future<_ProfileData> _load() async {
    final api = context.api;
    final profile = await api.myProfile();
    final results = await Future.wait<Object>([api.categories(), api.districts(profile.city.slug)]);
    _setProfile(profile);
    return (profile, results[0] as List<Category>, results[1] as List<Place>);
  }

  void _setProfile(ProviderDetail profile) {
    _draft?.dispose();
    _draft = ProfileDraft(from: profile);
    _profile = profile;
    _holder.text = profile.payoutAccountHolder;
    _rib.clear();
  }

  Future<void> _reload() async {
    final next = _load();
    setState(() {
      _data = next;
    });
    await next;
  }

  Future<void> _save() async {
    final l = context.l;
    setState(() => _saving = true);
    final changes = {
      ..._draft!.toJson(),
      'payout_account_holder': _holder.text.trim(),
      if (_rib.text.trim().isNotEmpty) 'payout_rib': _rib.text.replaceAll(' ', ''),
    };
    final ok = await runAction(context, () async {
      final updated = await context.api.updateProfile(changes);
      if (mounted) setState(() => _setProfile(updated));
    }, success: l.commonSaved);
    if (mounted) setState(() => _saving = false);
    if (ok && mounted) await context.session.refresh();
  }

  Future<XFile?> _pickImage() =>
      ImagePicker().pickImage(source: ImageSource.gallery, maxWidth: 2000, maxHeight: 2000, imageQuality: 85);

  Future<void> _changeAvatar() async {
    final file = await _pickImage();
    if (file == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    final ok = await runAction(context, () async {
      final updated = await context.api.uploadAvatar(bytes, file.name);
      if (mounted) setState(() => _profile = updated);
    }, success: context.l.commonSaved);
    if (ok) await _reload();
  }

  Future<void> _addPhoto() async {
    final file = await _pickImage();
    if (file == null || !mounted) return;
    final caption = await promptText(
      context,
      title: context.l.proAddPhoto,
      label: context.l.proCaption,
      multiline: false,
    );
    if (caption == null || !mounted) return;
    final bytes = await file.readAsBytes();
    if (!mounted) return;
    if (await runAction(context, () => context.api.addPortfolioImage(bytes, file.name, caption: caption))) {
      await _reload();
    }
  }

  Future<void> _deletePhoto(Portfolio p) async {
    final l = context.l;
    if (!await confirm(context, title: l.proAreaDeletePhoto, confirmLabel: l.commonDelete, danger: true)) return;
    if (mounted && await runAction(context, () => context.api.deletePortfolioImage(p.id))) await _reload();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.proProfile)),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: FilledButton(
            onPressed: _saving || _draft == null || !_draft!.isValid ? null : _save,
            child: Text(l.commonSave),
          ),
        ),
      ),
      body: AsyncBody(
        future: _data,
        onRetry: _reload,
        builder: (context, data) => Readable(child: _content(data)),
      ),
    );
  }

  Widget _content(_ProfileData data) {
    final l = context.l;
    final profile = _profile ?? data.$1;
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
      children: [
        if (profile.status != null && profile.status != 'approved')
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(providerStatusMessage(l, profile.status!), style: TextStyle(color: muted)),
          ),
        Row(
          children: [
            Avatar(name: profile.displayName, url: profile.avatarUrl, radius: 36),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  OutlinedButton.icon(
                    onPressed: _changeAvatar,
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(l.proAreaChangeAvatar),
                  ),
                  Text(l.proAreaUploadHint, style: TextStyle(color: muted, fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ProfileFields(draft: _draft!, categories: data.$2, districts: data.$3, onChanged: () => setState(() {})),
        Section(
          title: l.proPortfolio,
          trailing: TextButton.icon(
            onPressed: _addPhoto,
            icon: const Icon(Icons.add_a_photo_outlined),
            label: Text(l.proAddPhoto),
          ),
          child: profile.portfolio.isEmpty
              ? Text(l.proCheckPortfolio, style: TextStyle(color: muted))
              : GridView.count(
                  padding: EdgeInsets.zero,
                  crossAxisCount: 3,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 8,
                  crossAxisSpacing: 8,
                  children: [
                    for (final p in profile.portfolio)
                      Stack(
                        fit: StackFit.expand,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: p.imageUrl == null
                                ? ColoredBox(color: context.tones.quiet.background)
                                : Image.network(p.imageUrl!, fit: BoxFit.cover, semanticLabel: p.caption),
                          ),
                          PositionedDirectional(
                            top: 2,
                            end: 2,
                            child: IconButton.filledTonal(
                              visualDensity: VisualDensity.compact,
                              tooltip: l.proAreaDeletePhoto,
                              onPressed: () => _deletePhoto(p),
                              icon: const Icon(Icons.delete_outline, size: 18),
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
        ),
        Section(
          title: l.proPayoutAccount,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _holder,
                decoration: InputDecoration(labelText: l.proAccountHolder),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _rib,
                keyboardType: TextInputType.number,
                maxLength: 29,
                decoration: InputDecoration(
                  labelText: l.proRib,
                  helperText: profile.payoutRibLast4.isEmpty ? null : l.proRibSaved(profile.payoutRibLast4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
