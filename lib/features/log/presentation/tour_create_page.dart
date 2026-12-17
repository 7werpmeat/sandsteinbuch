import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/l10n/context_l10n.dart';
import '../../../data/photos/photo_store.dart';
import '../../../data/repositories/repository_providers.dart';
import '../domain/partner.dart';
import '../../routes/domain/climbing_route.dart';
import '../domain/tour.dart';
import '../domain/tour_book_entry.dart';
import 'photo_picker.dart';
import 'tour_style_localization.dart';

class TourCreatePage extends ConsumerStatefulWidget {
  const TourCreatePage({super.key, this.tourId, this.initialRouteId});

  final int? tourId;

  /// Preselected route for a new tour, e.g. from the route detail page.
  final int? initialRouteId;

  @override
  ConsumerState<TourCreatePage> createState() => _TourCreatePageState();
}

class _TourCreatePageState extends ConsumerState<TourCreatePage> {
  final _formKey = GlobalKey<FormState>();
  final _dateFieldKey = GlobalKey<FormFieldState<DateTime>>();
  final _notesController = TextEditingController();
  final _partnerNameController = TextEditingController();

  int? _selectedRouteId;
  DateTime _selectedDate = DateUtils.dateOnly(DateTime.now());
  final Set<int> _selectedPartnerIds = {};
  TourStyle _selectedStyle = TourStyle.vorstieg;
  bool _isSaving = false;

  /// Stored photo file name of the tour being edited.
  String? _photoName;
  PickedPhoto? _newPhoto;
  bool _photoRemoved = false;
  bool _isInitialized = false;

  @override
  void initState() {
    super.initState();
    _selectedRouteId = widget.initialRouteId;
  }

  @override
  void dispose() {
    _notesController.dispose();
    _partnerNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final routes = ref.watch(routeOptionsProvider);
    final partners = ref.watch(partnersProvider);
    final tour = widget.tourId == null
        ? null
        : ref.watch(tourBookEntryProvider(widget.tourId!));

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.tourId == null
              ? context.l10n.tourCreateTitle
              : context.l10n.tourEditTitle,
        ),
      ),
      body: routes.when(
        loading: () =>
            const Center(child: CircularProgressIndicator.adaptive()),
        error: (error, stackTrace) => _buildRetryState(
          context.l10n.tourRoutesLoadError,
          () => ref.invalidate(routeOptionsProvider),
        ),
        data: (availableRoutes) {
          if (availableRoutes.isEmpty) {
            return Center(child: Text(context.l10n.tourNoRoutesAvailable));
          }
          return partners.when(
            loading: () =>
                const Center(child: CircularProgressIndicator.adaptive()),
            error: (error, stackTrace) => _buildRetryState(
              context.l10n.tourPartnersLoadError,
              () => ref.invalidate(partnersProvider),
            ),
            data: (availablePartners) {
              if (tour == null) {
                return _buildForm(availableRoutes, availablePartners);
              }
              return tour.when(
                loading: () =>
                    const Center(child: CircularProgressIndicator.adaptive()),
                error: (error, stackTrace) => _buildRetryState(
                  context.l10n.tourBookLoadError,
                  () => ref.invalidate(tourBookEntryProvider(widget.tourId!)),
                ),
                data: (entry) {
                  if (entry == null) {
                    return Center(child: Text(context.l10n.tourNotFound));
                  }
                  _initializeFromEntry(entry);
                  return _buildForm(availableRoutes, availablePartners);
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildRetryState(String message, VoidCallback retry) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 12),
          FilledButton(onPressed: retry, child: Text(context.l10n.retryAction)),
        ],
      ),
    );
  }

  void _initializeFromEntry(TourBookEntry entry) {
    if (_isInitialized) return;
    _selectedRouteId = entry.tour.routeId;
    _selectedDate = entry.tour.date;
    _selectedStyle = entry.tour.style;
    _notesController.text = entry.tour.notes;
    _photoName = entry.tour.photoPath;
    _selectedPartnerIds.addAll(entry.partners.map((partner) => partner.id));
    _isInitialized = true;
  }

  Widget _buildForm(
    List<ClimbingRoute> availableRoutes,
    List<Partner> availablePartners,
  ) {
    final l10n = context.l10n;

    // Not a lazy ListView: every field must stay mounted, otherwise a field
    // scrolled out of view is skipped by validate() and its state is null.
    return Form(
      key: _formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<int>(
              key: const Key('tour-route-field'),
              // Unknown preselected ids fall back to "no route" instead of
              // tripping the dropdown assertion.
              initialValue:
                  availableRoutes.any((route) => route.id == _selectedRouteId)
                  ? _selectedRouteId
                  : null,
              decoration: InputDecoration(labelText: l10n.tourRouteLabel),
              isExpanded: true,
              hint: Text(l10n.tourSelectRoute),
              items: [
                for (final route in availableRoutes)
                  DropdownMenuItem<int>(
                    value: route.id,
                    child: Text(
                      '${route.name} · ${route.summit}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              validator: (value) =>
                  value == null ? l10n.tourRouteRequired : null,
              onChanged: (value) => setState(() => _selectedRouteId = value),
            ),
            const SizedBox(height: 16),
            FormField<DateTime>(
              key: _dateFieldKey,
              initialValue: _selectedDate,
              validator: (date) {
                if (date == null) return l10n.tourDateRequired;
                if (DateUtils.dateOnly(date)
                    .isAfter(DateUtils.dateOnly(DateTime.now()))) {
                  return l10n.tourDateFutureError;
                }
                return null;
              },
              builder: (field) {
                final date = field.value;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l10n.tourDateLabel),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      key: const Key('tour-date-picker'),
                      onPressed: () => _selectDate(field),
                      icon: const Icon(Icons.calendar_today),
                      label: Text(
                        date == null
                            ? l10n.tourSelectDate
                            : MaterialLocalizations.of(context)
                                  .formatMediumDate(date),
                      ),
                    ),
                    if (field.errorText != null)
                      Padding(
                        padding: const EdgeInsets.only(left: 12, top: 4),
                        child: Text(
                          field.errorText!,
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<TourStyle>(
              key: const Key('tour-style-field'),
              initialValue: _selectedStyle,
              decoration: InputDecoration(labelText: l10n.tourStyleLabel),
              isExpanded: true,
              items: [
                for (final style in TourStyle.values)
                  DropdownMenuItem(
                    value: style,
                    child: Text(tourStyleLabel(l10n, style)),
                  ),
              ],
              onChanged: (value) {
                if (value != null) setState(() => _selectedStyle = value);
              },
            ),
            const SizedBox(height: 16),
            InputDecorator(
              decoration: InputDecoration(
                labelText: l10n.tourPartnersLabel,
                border: const OutlineInputBorder(),
              ),
              child: Column(
                children: [
                  for (final partner in availablePartners)
                    CheckboxListTile.adaptive(
                      key: ValueKey('tour-partner-${partner.id}'),
                      contentPadding: EdgeInsets.zero,
                      controlAffinity: ListTileControlAffinity.leading,
                      title: Text(partner.name),
                      value: _selectedPartnerIds.contains(partner.id),
                      onChanged: (selected) {
                        setState(() {
                          if (selected ?? false) {
                            _selectedPartnerIds.add(partner.id);
                          } else {
                            _selectedPartnerIds.remove(partner.id);
                          }
                        });
                      },
                    ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: OutlinedButton.icon(
                      key: const Key('tour-add-partner-button'),
                      onPressed: _addPartner,
                      icon: const Icon(Icons.person_add_alt_1),
                      label: Text(l10n.tourAddPartnerAction),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              key: const Key('tour-notes-field'),
              controller: _notesController,
              decoration: InputDecoration(labelText: l10n.tourNotesLabel),
              maxLength: 1000,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
            ),
            const SizedBox(height: 8),
            _buildPhotoSection(),
            const SizedBox(height: 16),
            FilledButton(
              key: const Key('tour-submit-button'),
              onPressed: _isSaving ? null : _saveTour,
              child: Text(
                widget.tourId == null
                    ? l10n.tourSaveAction
                    : l10n.tourUpdateAction,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _selectDate(FormFieldState<DateTime> field) async {
    final today = DateUtils.dateOnly(DateTime.now());
    final selectedDate = await showDatePicker(
      context: context,
      initialDate: field.value ?? today,
      firstDate: DateTime(1900),
      lastDate: today,
    );
    if (selectedDate != null) {
      field.didChange(DateUtils.dateOnly(selectedDate));
    }
  }

  Future<void> _saveTour() async {
    if (!_formKey.currentState!.validate()) return;

    final date = _dateFieldKey.currentState!.value!;
    setState(() => _isSaving = true);
    final store = await ref.read(photoStoreProvider.future);
    String? savedNewPhoto;
    try {
      final repository = ref.read(tourRepositoryProvider);
      final picked = _newPhoto;
      if (picked != null && store != null) {
        savedNewPhoto = await store.save(
          picked.bytes,
          extension: picked.extension,
        );
      }
      final tour = Tour(
        id: widget.tourId ?? 0,
        routeId: _selectedRouteId!,
        date: date,
        style: _selectedStyle,
        notes: _notesController.text.trim(),
        photoPath: savedNewPhoto ?? (_photoRemoved ? null : _photoName),
      );
      if (widget.tourId == null) {
        await repository.create(tour, partnerIds: _selectedPartnerIds.toList());
      } else {
        await repository.update(tour, partnerIds: _selectedPartnerIds.toList());
      }
    } on Exception {
      // Do not leave an orphaned file when the tour could not be written.
      await store?.delete(savedNewPhoto);
      if (!mounted) return;
      setState(() => _isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.tourId == null
                ? context.l10n.tourSaveError
                : context.l10n.tourUpdateError,
          ),
        ),
      );
      return;
    }
    if (!mounted) return;
    context.pop();
  }

  Future<void> _addPartner() async {
    final l10n = context.l10n;
    _partnerNameController.clear();
    final name = await showDialog<String>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setDialogState) => AlertDialog(
          title: Text(l10n.tourAddPartnerAction),
          content: TextField(
            key: const Key('new-partner-name-field'),
            controller: _partnerNameController,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: l10n.tourPartnerNameLabel),
            onChanged: (_) => setDialogState(() {}),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.tourCancelAction),
            ),
            FilledButton(
              key: const Key('new-partner-save-button'),
              onPressed: _partnerNameController.text.trim().isEmpty
                  ? null
                  : () =>
                        Navigator.of(dialogContext)
                            .pop(_partnerNameController.text.trim()),
              child: Text(l10n.tourAddPartnerAction),
            ),
          ],
        ),
      ),
    );

    if (name == null || !mounted) return;
    try {
      final partnerId = await ref
          .read(partnerRepositoryProvider)
          .createPartner(name);
      if (!mounted) return;
      setState(() => _selectedPartnerIds.add(partnerId));
    } on Exception {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.tourPartnerAddError)));
    }
  }

  Future<void> _pickPhoto({required bool camera}) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    try {
      final picked = await ref.read(photoPickerProvider)(camera: camera);
      if (picked == null || !mounted) return;
      if (picked.bytes.length > PhotoStore.maxBytes) {
        messenger.showSnackBar(SnackBar(content: Text(l10n.tourPhotoTooLarge)));
        return;
      }
      setState(() => _newPhoto = picked);
    } on Exception {
      messenger.showSnackBar(SnackBar(content: Text(l10n.tourPhotoError)));
    }
  }

  Widget _buildPhotoSection() {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final store = ref.watch(photoStoreProvider).value;
    final existing = _photoRemoved ? null : store?.resolve(_photoName);
    // Broken or missing files show an icon instead of throwing (P09-A4).
    Widget broken(BuildContext _, Object _, StackTrace? _) => ColoredBox(
      color: theme.colorScheme.surfaceContainer,
      child: Icon(
        Icons.broken_image_outlined,
        size: 48,
        color: theme.colorScheme.onSurfaceVariant,
      ),
    );
    final Widget? preview = _newPhoto != null
        ? Image.memory(
            _newPhoto!.bytes,
            fit: BoxFit.cover,
            errorBuilder: broken,
          )
        : existing != null
        ? Image.file(existing, fit: BoxFit.cover, errorBuilder: broken)
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.tourPhotoLabel, style: theme.textTheme.titleSmall),
        const SizedBox(height: 8),
        if (preview != null) ...[
          ClipRRect(
            key: const Key('tour-photo-preview'),
            borderRadius: BorderRadius.circular(12),
            child: AspectRatio(
              aspectRatio: 4 / 3,
              child: Semantics(
                image: true,
                label: l10n.tourPhotoLabel,
                child: preview,
              ),
            ),
          ),
          TextButton.icon(
            key: const Key('tour-photo-remove'),
            onPressed: () => setState(() {
              _newPhoto = null;
              _photoRemoved = true;
            }),
            icon: const Icon(Icons.delete_outline),
            label: Text(l10n.tourPhotoRemove),
          ),
        ] else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              if (ref.watch(cameraAvailableProvider))
                OutlinedButton.icon(
                  key: const Key('tour-photo-camera'),
                  onPressed: () => _pickPhoto(camera: true),
                  icon: const Icon(Icons.photo_camera_outlined),
                  label: Text(l10n.tourPhotoCamera),
                ),
              OutlinedButton.icon(
                key: const Key('tour-photo-gallery'),
                onPressed: () => _pickPhoto(camera: false),
                icon: const Icon(Icons.photo_library_outlined),
                label: Text(l10n.tourPhotoGallery),
              ),
            ],
          ),
      ],
    );
  }
}
