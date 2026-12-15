import 'package:flutter/material.dart';
import '../routes/aqari_route_names.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class SavedInvestmentCalculationsScreen extends StatefulWidget {
  const SavedInvestmentCalculationsScreen({super.key});

  @override
  State<SavedInvestmentCalculationsScreen> createState() =>
      _SavedInvestmentCalculationsScreenState();
}

class _SavedInvestmentCalculationsScreenState
    extends State<SavedInvestmentCalculationsScreen> {
  String _filter = 'all'; // all, roi, yield
  final Set<int> _selectedForCompare = {0, 2};

  List<_SavedCalc> get _items => AqariAppState.instance.savedCalculations
      .map(
        (c) => _SavedCalc(
          title: AqariAppState.instance.isArabic ? c.titleAr : c.title,
          type: c.kind == 'rental_yield' ? 'yield' : 'roi',
          badge: c.kind == 'rental_yield'
              ? tr('Rental Yield', 'العائد الإيجاري')
              : tr('ROI Calculation', 'حساب العائد'),
          date: tr('Saved Session', 'محفوظ الآن'),
          valueLabel: tr('SUMMARY', 'الملخص'),
          value: AqariAppState.instance.isArabic ? c.summaryAr : c.summary,
          metric: c.primaryValue,
        ),
      )
      .toList();

  @override
  Widget build(BuildContext context) {
    final visible = _filter == 'all'
        ? _items
        : _items.where((e) => e.type == _filter).toList();
    final selectedCards = _selectedForCompare
        .where((i) => i < _items.length)
        .map((i) => _items[i])
        .take(2)
        .toList();

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new,
              size: 20, color: AqariColors.primary),
          onPressed: () => Navigator.maybePop(context),
        ),
        centerTitle: true,
        title: Text(
          tr('Saved Calculations', 'الحسابات المحفوظة'),
          style: AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Portfolio Vault Header
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Image.asset('assets/images/logo.png', height: 26),
                    const SizedBox(width: 8),
                    Text(
                      tr('Portfolio Vault', 'خزينة المحفظة'),
                      style: AqariTypography.labelMd
                          .copyWith(color: AqariColors.onSurfaceVariant),
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AqariColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    tr('${_items.length} SAVED', '${_items.length} محفوظ'),
                    style: AqariTypography.labelSm
                        .copyWith(color: AqariColors.onSecondaryContainer),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Filter Pills & Compare Pill
            Row(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _filterBtn(
                          tr('All (${_items.length})', 'الكل (${_items.length})'),
                          'all',
                        ),
                        const SizedBox(width: 6),
                        _filterBtn(tr('ROI (2)', 'العائد ROI (2)'), 'roi'),
                        const SizedBox(width: 6),
                        _filterBtn(
                          tr('Rental Yield (1)', 'عائد الإيجار (1)'),
                          'yield',
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: AqariColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.compare_arrows,
                          size: 16, color: AqariColors.onSecondaryContainer),
                      const SizedBox(width: 4),
                      Text(
                        tr(
                          'Compare (${_selectedForCompare.length})',
                          'مقارنة (${_selectedForCompare.length})',
                        ),
                        style: AqariTypography.labelMd
                            .copyWith(color: AqariColors.onSecondaryContainer),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Saved Calculation Cards
            ...List.generate(visible.length, (vIdx) {
              final item = visible[vIdx];
              final origIdx = _items.indexOf(item);
              final selected = _selectedForCompare.contains(origIdx);
              final isRoi = item.type == 'roi';

              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLowest,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        GestureDetector(
                          onTap: () {
                            setState(() {
                              if (selected) {
                                _selectedForCompare.remove(origIdx);
                              } else {
                                _selectedForCompare.add(origIdx);
                              }
                            });
                          },
                          child: Container(
                            width: 22,
                            height: 22,
                            margin: const EdgeInsets.only(top: 2),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AqariColors.primary
                                  : AqariColors.surfaceContainerHigh,
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: selected
                                ? const Icon(Icons.check,
                                    size: 14, color: Colors.white)
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.title == 'Cairo Gate Penthouse P802'
                                    ? tr('Cairo Gate Penthouse P802', 'بنتهاوس كايرو جيت P802')
                                    : item.title == 'Swan Lake Townhouse V14'
                                        ? tr('Swan Lake Townhouse V14', 'تاون هاوس سوان ليك V14')
                                        : tr('Iconic Tower Executive Office', 'مكتب تنفيذي بالبرج الأيقوني'),
                                style: AqariTypography.headlineSm.copyWith(
                                    color: AqariColors.onSurface, fontSize: 16),
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 8, vertical: 3),
                                    decoration: BoxDecoration(
                                      color: isRoi
                                          ? AqariColors.primaryFixed
                                          : AqariColors.secondaryContainer,
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      isRoi
                                          ? tr('ROI Calculation', 'حساب العائد')
                                          : tr('Rental Yield', 'عائد الإيجار'),
                                      style: AqariTypography.labelSm.copyWith(
                                        color: isRoi
                                            ? AqariColors.onPrimaryFixed
                                            : AqariColors.onSecondaryContainer,
                                        fontSize: 10,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text(
                                    item.date.replaceAll('Dec', tr('Dec', 'ديسمبر')),
                                    style: AqariTypography.bodySm.copyWith(
                                        color: AqariColors.onSurfaceVariant),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLow,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                  item.valueLabel == 'PROPERTY VALUE'
                                      ? tr('PROPERTY VALUE', 'قيمة العقار')
                                      : tr('INVESTMENT', 'رأس المال'),
                                  style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                      fontSize: 10)),
                              Text(item.value.replaceAll('EGP', tr('EGP', 'ج.م')),
                                  style: AqariTypography.labelLg
                                      .copyWith(color: AqariColors.onSurface)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(tr('RESULT', 'النتيجة'),
                                  style: AqariTypography.labelSm.copyWith(
                                      color: AqariColors.onSurfaceVariant,
                                      fontSize: 10)),
                              Text(
                                  item.metric
                                      .replaceAll('Est. ROI', tr('Est. ROI', 'عائد متوقع'))
                                      .replaceAll('Net Yield', tr('Net Yield', 'صافي العائد')),
                                  style: AqariTypography.labelLg.copyWith(
                                      color: AqariColors.emeraldText)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AqariColors.primary,
                            foregroundColor: AqariColors.onPrimary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(9),
                            ),
                          ),
                          onPressed: () => Navigator.of(
                            context,
                          ).pushNamed(AqariRouteNames.roiCalculator),
                          icon: const Icon(Icons.open_in_new, size: 15),
                          label: Text(tr('Open', 'فتح')),
                        ),
                        Row(
                          children: [
                            TextButton.icon(
                              style: TextButton.styleFrom(
                                backgroundColor: AqariColors.surfaceContainer,
                                foregroundColor: AqariColors.onSurfaceVariant,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(9),
                                ),
                              ),
                              onPressed: () {
                                setState(() {
                                  _items.add(item);
                                });
                              },
                              icon: const Icon(Icons.content_copy, size: 15),
                              label: Text(tr('Duplicate', 'نسخ')),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AqariColors.surfaceContainer,
                                borderRadius: BorderRadius.circular(9),
                              ),
                              child: IconButton(
                                padding: EdgeInsets.zero,
                                icon: const Icon(Icons.delete_outline,
                                    size: 18, color: AqariColors.error),
                                onPressed: () {
                                  setState(() {
                                    _items.removeAt(origIdx);
                                    _selectedForCompare.remove(origIdx);
                                  });
                                },
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              );
            }),

            // Side-by-Side Comparison Navy Card
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AqariColors.primaryContainer,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.analytics,
                              size: 18, color: AqariColors.secondaryFixed),
                          const SizedBox(width: 6),
                          Text(tr('Side-by-Side Comparison', 'مقارنة جنباً إلى جنب'),
                              style: AqariTypography.labelLg
                                  .copyWith(color: AqariColors.onPrimary)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AqariColors.surface.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          tr(
                            '${_selectedForCompare.length} Selected',
                            'تم اختيار ${_selectedForCompare.length}',
                          ),
                          style: AqariTypography.labelSm
                              .copyWith(color: AqariColors.secondaryFixed),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (selectedCards.isEmpty)
                    Text(
                      tr(
                        'Select up to 2 properties above to compare returns.',
                        'اختر حتى عقارين من الأعلى لمقارنة العوائد.',
                      ),
                      style: AqariTypography.bodySm
                          .copyWith(color: AqariColors.primaryFixedDim),
                    )
                  else
                    Row(
                      children: selectedCards.map((c) {
                        return Expanded(
                          child: Container(
                            margin: EdgeInsets.only(
                                right: c == selectedCards.first &&
                                        selectedCards.length > 1
                                    ? 8
                                    : 0),
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AqariColors.surface.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                    c.title == 'Cairo Gate Penthouse P802'
                                        ? tr('Cairo Gate Penthouse P802', 'بنتهاوس كايرو جيت P802')
                                        : c.title == 'Swan Lake Townhouse V14'
                                            ? tr('Swan Lake Townhouse V14', 'تاون هاوس سوان ليك V14')
                                            : tr('Iconic Tower Executive Office', 'مكتب تنفيذي بالبرج الأيقوني'),
                                    style: AqariTypography.labelMd.copyWith(
                                        color: AqariColors.onPrimary),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis),
                                const SizedBox(height: 3),
                                Text(
                                    c.metric
                                        .replaceAll('Est. ROI', tr('Est. ROI', 'عائد متوقع'))
                                        .replaceAll('Net Yield', tr('Net Yield', 'صافي العائد')),
                                    style: AqariTypography.headlineSm.copyWith(
                                        color: AqariColors.tertiaryFixedDim,
                                        fontSize: 15)),
                                Text(c.value.replaceAll('EGP', tr('EGP', 'ج.م')),
                                    style: AqariTypography.bodySm.copyWith(
                                        color: AqariColors.primaryFixedDim)),
                              ],
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // New Calculation CTA
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primary,
                  foregroundColor: AqariColors.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.of(
                    context,
                  ).pushNamed(AqariRouteNames.investmentCalculators);
                },
                icon: const Icon(Icons.add, size: 20),
                label: Text(tr('New Calculation', 'حسبة جديدة')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterBtn(String label, String key) {
    final active = _filter == key;
    return ChoiceChip(
      label: Text(label),
      selected: active,
      selectedColor: AqariColors.primary,
      backgroundColor: AqariColors.surfaceContainerLowest,
      labelStyle: AqariTypography.labelMd.copyWith(
        color: active ? AqariColors.onPrimary : AqariColors.onSurfaceVariant,
      ),
      onSelected: (_) => setState(() => _filter = key),
    );
  }
}

class _SavedCalc {
  final String title;
  final String type;
  final String badge;
  final String date;
  final String valueLabel;
  final String value;
  final String metric;

  const _SavedCalc({
    required this.title,
    required this.type,
    required this.badge,
    required this.date,
    required this.valueLabel,
    required this.value,
    required this.metric,
  });
}
