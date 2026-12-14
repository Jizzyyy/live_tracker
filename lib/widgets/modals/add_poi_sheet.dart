import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';

import '../../models/tracker_models.dart';
import '../../providers/tracker_providers.dart';
import '../../utils/app_theme.dart';
import '../../utils/custom_snackbar.dart';
import '../../utils/ui_helpers.dart';

class AddPoiSheet extends ConsumerStatefulWidget {
  final LatLng point;

  const AddPoiSheet({super.key, required this.point});

  @override
  ConsumerState<AddPoiSheet> createState() => _AddPoiSheetState();
}

class _AddPoiSheetState extends ConsumerState<AddPoiSheet> {
  final _titleController = TextEditingController();
  PoiCategory _selectedCategory = PoiCategory.rendezvous;
  String? _errorMessage;

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(appStringsProvider);
    final colors = AppTheme.of(context);

    return EditorialSheetContainer(
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EditorialSheetHeader(
              title: s.sharedTacticalPoi,
              subtitle:
                  '${widget.point.latitude.toStringAsFixed(5)}, ${widget.point.longitude.toStringAsFixed(5)}',
              icon: Icons.add_location_alt_rounded,
            ),
            const SizedBox(height: 20),
            Text(
              s.poiCategoryLabel.toUpperCase(),
              style: AppTextStyles.hudLabel(
                fontSize: 10,
                color: colors.inkSecondary,
              ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _categoryChip(
                  PoiCategory.rendezvous,
                  'Rendezvous',
                  Icons.flag_rounded,
                  colors.inkPrimary,
                ),
                _categoryChip(
                  PoiCategory.fuel,
                  'SPBU',
                  Icons.local_gas_station_rounded,
                  colors.statusWarning,
                ),
                _categoryChip(
                  PoiCategory.hazard,
                  'Bahaya / Rintangan',
                  Icons.warning_amber_rounded,
                  colors.statusDanger,
                ),
                _categoryChip(
                  PoiCategory.rest,
                  'Rest Area',
                  Icons.hotel_rounded,
                  colors.statusOnline,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              s.poiNameLabel.toUpperCase(),
              style: AppTextStyles.hudLabel(
                fontSize: 10,
                color: colors.inkSecondary,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _titleController,
              autofocus: true,
              onChanged: (_) {
                if (_errorMessage != null) {
                  setState(() => _errorMessage = null);
                }
              },
              style: AppTextStyles.body(fontSize: 14, color: colors.inkPrimary),
              decoration: InputDecoration(
                hintText: s.poiNameHint,
                errorText: _errorMessage,
              ),
            ),
            const SizedBox(height: 20),
            EditorialPillButton(
              label: s.dropPinButton,
              icon: Icons.pin_drop_rounded,
              expand: true,
              padding: const EdgeInsets.symmetric(vertical: 14),
              onPressed: () {
                final title = _titleController.text.trim();
                if (title.isEmpty) {
                  setState(() => _errorMessage = s.poiNameEmptyError);
                  HapticFeedback.lightImpact();
                  return;
                }

                HapticFeedback.mediumImpact();
                final id = 'poi_${DateTime.now().millisecondsSinceEpoch}';
                final userName = ref.read(appSettingsProvider).userName.trim();
                final poi = SharedPoi(
                  id: id,
                  title: title,
                  latitude: widget.point.latitude,
                  longitude: widget.point.longitude,
                  category: _selectedCategory,
                  createdBy: userName.isNotEmpty ? userName : 'Me',
                  createdAt: DateTime.now(),
                );

                ref.read(roomProvider.notifier).createPoi(poi);
                Navigator.pop(context);
                CustomSnackbar.show(
                  context,
                  message: s.poiPlacedSuccess(poi.title),
                  type: SnackbarType.success,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _categoryChip(
    PoiCategory category,
    String label,
    IconData icon,
    Color accentColor,
  ) {
    final colors = AppTheme.of(context);
    final isSelected = _selectedCategory == category;
    return ChoiceChip(
      avatar: Icon(
        icon,
        size: 16,
        color: isSelected ? colors.pillPrimaryFg : accentColor,
      ),
      label: Text(label),
      selected: isSelected,
      selectedColor: colors.pillPrimaryBg,
      backgroundColor: colors.surfaceElevated,
      side: BorderSide(
        color: isSelected ? colors.pillPrimaryBg : colors.hairlineBorder,
      ),
      labelStyle: AppTextStyles.caption(
        fontSize: 12,
        fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
        color: isSelected ? colors.pillPrimaryFg : colors.inkPrimary,
      ),
      onSelected: (val) {
        if (val) setState(() => _selectedCategory = category);
      },
    );
  }
}
