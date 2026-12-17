import 'package:flutter/material.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_profile_avatar.dart';

class WatchlistAlertSettingsScreen extends StatefulWidget {
  const WatchlistAlertSettingsScreen({super.key});

  @override
  State<WatchlistAlertSettingsScreen> createState() =>
      _WatchlistAlertSettingsScreenState();
}

class _WatchlistAlertSettingsScreenState
    extends State<WatchlistAlertSettingsScreen> {
  String _scope = 'all';
  bool _priceReductionOn = true;
  String _minDrop = '> 2% Drop';
  bool _valuationShiftsOn = true;
  bool _availabilityOn = true;
  bool _newCompOn = false;
  bool _reanalysisDueOn = true;

  bool _pushChannel = true;
  bool _emailChannel = true;
  bool _smsChannel = false;

  int get _enabledCount =>
      (_priceReductionOn ? 1 : 0) +
      (_valuationShiftsOn ? 1 : 0) +
      (_availabilityOn ? 1 : 0) +
      (_newCompOn ? 1 : 0) +
      (_reanalysisDueOn ? 1 : 0);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            size: 20,
            color: AqariColors.primary,
          ),
          onPressed: () => Navigator.of(context).maybePop(),
        ),
        title: Text(
          tr('Watchlist Alert Settings', 'إعدادات تنبيهات المراقبة'),
          style: AqariTypography.headlineSm.copyWith(
            color: AqariColors.primary,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, left: 4),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeaderSection(),
            const SizedBox(height: 20),
            _buildScopeSection(),
            const SizedBox(height: 22),
            _buildTriggersSection(),
            const SizedBox(height: 22),
            _buildDeliveryChannelsSection(),
            const SizedBox(height: 18),
            _buildNoiseProtocolBanner(),
            const SizedBox(height: 20),
            _buildActionButtons(context),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderSection() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AqariColors.outlineVariant.withValues(alpha: 0.55),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AqariColors.secondaryContainer.withValues(alpha: 0.45),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tr('OPPORTUNITY RADAR', 'رادار الفرص'),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.goldDark,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.7,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                tr('• NOTIFICATION CONTROLS', '• التحكم في التنبيهات'),
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.slateCustom,
                  letterSpacing: 0.6,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            tr('Watchlist Alert Preferences', 'تفضيلات تنبيهات قائمة المراقبة'),
            style: AqariTypography.headlineMd.copyWith(
              color: AqariColors.primary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            tr(
              'Set custom triggers for asking price drops, valuation re-indexes, and new district comps to stay ahead of the market.',
              'حدد تنبيهات مخصصة عند انخفاض الأسعار أو تحديث التقييم الذكي أو طرح وحدات مماثلة جديدة.',
            ),
            style: AqariTypography.bodyMd.copyWith(
              color: AqariColors.onSurfaceVariant,
              height: 1.45,
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AqariColors.emeraldBg,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: AqariColors.emeraldText,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 7),
                    Text(
                      tr(
                        'Active Radar: $_enabledCount Alerts Enabled',
                        'الرادار نشط: $_enabledCount تنبيهات مفعلة',
                      ),
                      style: AqariTypography.labelMd.copyWith(
                        color: AqariColors.emeraldText,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  tr('4 Watched Assets', '4 أصول مراقبة'),
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildScopeSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('Configuration Scope', 'نطاق التفعيل'),
          style: AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
        ),
        const SizedBox(height: 10),
        _buildScopeCard(
          value: 'all',
          title: tr(
            'Apply to all 4 Watched Properties',
            'تطبيق على جميع العقارات المراقبة (4)',
          ),
          subtitle: tr(
            'Global sync across New Cairo & Sheikh Zayed assets',
            'مزامنة شاملة عبر عقارات القاهرة الجديدة والشيخ زايد',
          ),
          trailing: _scope == 'all'
              ? Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AqariColors.emeraldBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    tr('ACTIVE', 'نشط'),
                    style: AqariTypography.labelSm.copyWith(
                      color: AqariColors.emeraldText,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : null,
        ),
        const SizedBox(height: 10),
        _buildScopeCard(
          value: 'custom',
          title: tr(
            'Customize per individual property',
            'تخصيص لكل عقار على حدة',
          ),
          subtitle: tr(
            'Granular rules for high-intent target penthouses',
            'قواعد تفصيلية للوحدات المستهدفة',
          ),
          trailing: const Icon(
            Icons.chevron_right_rounded,
            color: AqariColors.slateCustom,
            size: 20,
          ),
        ),
      ],
    );
  }

  Widget _buildScopeCard({
    required String value,
    required String title,
    required String subtitle,
    Widget? trailing,
  }) {
    final selected = _scope == value;
    return InkWell(
      onTap: () => setState(() => _scope = value),
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AqariColors.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected
                ? AqariColors.primary
                : AqariColors.outlineVariant.withValues(alpha: 0.6),
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 20,
              height: 20,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AqariColors.primary : AqariColors.outline,
                  width: 2,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: const BoxDecoration(
                          color: AqariColors.primary,
                          shape: BoxShape.circle,
                        ),
                      ),
                    )
                  : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: AqariTypography.labelLg.copyWith(
                      color: AqariColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (trailing != null) ...[
              const SizedBox(width: 8),
              trailing,
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildTriggersSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              tr('Investor Trigger Criteria', 'معايير التنبيه للمستثمر'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: AqariColors.primaryContainer.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                tr('SMART RE-INDEX', 'إعادة تقييم ذكية'),
                style: AqariTypography.labelSm.copyWith(
                  color: AqariColors.primary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        _buildTriggerCard(
          icon: Icons.trending_down_rounded,
          title: tr('Asking Price Reductions', 'تخفيضات السعر المطلوب'),
          subtitle: tr(
            'Notify immediately when a developer or seller lowers list price.',
            'تنبيه فوري عندما يخفض المطور أو البائع السعر المعروض.',
          ),
          value: _priceReductionOn,
          onChanged: (v) => setState(() => _priceReductionOn = v),
          extraContent: _priceReductionOn
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 12),
                    Text(
                      tr('TRIGGER MINIMUM DROP', 'الحد الأدنى للانخفاض'),
                      style: AqariTypography.labelSm.copyWith(
                        color: AqariColors.slateCustom,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: ['Any amount', '> 2% Drop', '> 5% Drop']
                          .map((option) {
                            final isSelected = _minDrop == option;
                            final optLabel = option == 'Any amount'
                                ? tr('Any amount', 'أي انخفاض')
                                : option == '> 5% Drop'
                                    ? tr('> 5% Drop', 'أكثر من 5%')
                                    : tr('> 2% Drop', 'أكثر من 2%');
                            return ChoiceChip(
                              label: Text(optLabel),
                              selected: isSelected,
                              onSelected: (_) =>
                                  setState(() => _minDrop = option),
                              selectedColor: AqariColors.primary,
                              backgroundColor: AqariColors.surfaceContainerLow,
                              labelStyle: AqariTypography.labelMd.copyWith(
                                color: isSelected
                                    ? AqariColors.onPrimary
                                    : AqariColors.onSurface,
                                fontWeight: FontWeight.w600,
                              ),
                              side: BorderSide(
                                color: isSelected
                                    ? AqariColors.primary
                                    : AqariColors.outlineVariant,
                              ),
                            );
                          })
                          .toList(),
                    ),
                  ],
                )
              : null,
        ),
        const SizedBox(height: 12),
        _buildTriggerCard(
          icon: Icons.auto_graph_rounded,
          title: tr('AI Valuation Shifts', 'تغيرات التقييم الذكي'),
          subtitle: tr(
            'Track changes in estimated fair market value vs asking ask.',
            'تتبع التغيرات في القيمة السوقية العادلة مقارنة بالسعر المطلوب.',
          ),
          value: _valuationShiftsOn,
          onChanged: (v) => setState(() => _valuationShiftsOn = v),
          extraContent: Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.schedule_rounded,
                  size: 14,
                  color: AqariColors.goldDark,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    tr(
                      'Cadence: Quarterly re-index & instant comp shifts',
                      'الدورية: تحديث ربع سنوي وتغيرات فورية للمقارنات',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildTriggerCard(
          icon: Icons.verified_outlined,
          title: tr('Property Availability Status', 'تحديثات توفر العقار'),
          subtitle: tr(
            'Alert if unit goes under contract, is reserved, or relisted.',
            'تنبيه إذا تم حجز الوحدة أو التعاقد عليها أو إعادة طرحها.',
          ),
          value: _availabilityOn,
          onChanged: (v) => setState(() => _availabilityOn = v),
        ),
        const SizedBox(height: 12),
        _buildTriggerCard(
          icon: Icons.compare_arrows_rounded,
          title: tr('New Comparable Listed', 'طرح وحدات مماثلة جديدة'),
          subtitle: tr(
            'Get alerted when similar units launch in the same compound.',
            'استلم تنبيهاً عند طرح وحدات مشابهة في نفس الكمبوند.',
          ),
          value: _newCompOn,
          onChanged: (v) => setState(() => _newCompOn = v),
          extraContent: Container(
            margin: const EdgeInsets.only(top: 10),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              color: AqariColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  tr('Match Range', 'نطاق المطابقة'),
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                ),
                Text(
                  tr('Within ±10% asking price', 'ضمن ±10% من السعر'),
                  style: AqariTypography.labelMd.copyWith(
                    color: AqariColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        _buildTriggerCard(
          icon: Icons.analytics_outlined,
          title: tr('Reanalysis & Feasibility Due', 'موعد إعادة دراسة الجدوى'),
          subtitle: tr(
            'Reminder when rental yield or resale projections need refresh.',
            'تذكير عندما تحتاج توقعات العائد أو إعادة البيع إلى تحديث.',
          ),
          value: _reanalysisDueOn,
          onChanged: (v) => setState(() => _reanalysisDueOn = v),
        ),
      ],
    );
  }

  Widget _buildTriggerCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    Widget? extraContent,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AqariColors.outlineVariant.withValues(alpha: 0.6),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AqariColors.surfaceContainerLow,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 19, color: AqariColors.primary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AqariTypography.labelLg.copyWith(
                        color: AqariColors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: AqariTypography.bodySm.copyWith(
                        color: AqariColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                value: value,
                onChanged: onChanged,
                activeTrackColor: AqariColors.primary,
              ),
            ],
          ),
          if (extraContent != null) extraContent,
        ],
      ),
    );
  }

  Widget _buildDeliveryChannelsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          tr('Delivery Channels', 'قنوات استلام التنبيهات'),
          style: AqariTypography.headlineSm.copyWith(color: AqariColors.primary),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            color: AqariColors.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AqariColors.outlineVariant.withValues(alpha: 0.6),
            ),
          ),
          child: Column(
            children: [
              _buildChannelRow(
                icon: Icons.notifications_active_outlined,
                label: tr('Push Notifications', 'الإشعارات الفورية'),
                active: _pushChannel,
                onTap: () => setState(() => _pushChannel = !_pushChannel),
              ),
              Divider(
                height: 1,
                color: AqariColors.outlineVariant.withValues(alpha: 0.4),
              ),
              _buildChannelRow(
                icon: Icons.mail_outline_rounded,
                label: tr('Email Executive Digest', 'الملخص البريدي'),
                active: _emailChannel,
                onTap: () => setState(() => _emailChannel = !_emailChannel),
              ),
              Divider(
                height: 1,
                color: AqariColors.outlineVariant.withValues(alpha: 0.4),
              ),
              _buildChannelRow(
                icon: Icons.sms_outlined,
                label: tr('SMS Urgent Alerts', 'تنبيهات SMS العاجلة'),
                active: _smsChannel,
                onTap: () => setState(() => _smsChannel = !_smsChannel),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildChannelRow({
    required IconData icon,
    required String label,
    required bool active,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Row(
          children: [
            Icon(icon, size: 19, color: AqariColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: AqariTypography.labelLg.copyWith(
                  color: AqariColors.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: active
                    ? AqariColors.emeraldBg
                    : AqariColors.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Text(
                active ? tr('● Active', '● مفعل') : tr('Disabled', 'معطل'),
                style: AqariTypography.labelSm.copyWith(
                  color: active
                      ? AqariColors.emeraldText
                      : AqariColors.slateCustom,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNoiseProtocolBanner() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AqariColors.secondaryFixedDim.withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.shield_outlined,
            size: 20,
            color: AqariColors.goldDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Noise Prevention Protocol', 'بروتوكول منع الإزعاج'),
                  style: AqariTypography.labelLg.copyWith(
                    color: AqariColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  tr(
                    'Batching prevents duplicate alerts if multiple comp shifts occur within the same 6-hour trading window.',
                    'يتم تجميع التنبيهات المتشابهة لمنع التكرار عند حدوث تغيرات متتالية خلال نفس الفترة.',
                  ),
                  style: AqariTypography.bodySm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AqariColors.primary,
              foregroundColor: AqariColors.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              elevation: 0,
            ),
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    tr(
                      'Saved $_enabledCount watchlist alert rules ($_minDrop threshold)',
                      'تم حفظ $_enabledCount قواعد لتنبيهات المراقبة',
                    ),
                  ),
                ),
              );
            },
            child: Text(
              tr('Save Alert Preferences', 'حفظ تفضيلات التنبيهات'),
              style: AqariTypography.labelLg.copyWith(
                color: AqariColors.onPrimary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 46,
          child: OutlinedButton(
            style: OutlinedButton.styleFrom(
              foregroundColor: AqariColors.primary,
              side: BorderSide(
                color: AqariColors.outlineVariant.withValues(alpha: 0.8),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
            onPressed: () {
              setState(() {
                _scope = 'all';
                _priceReductionOn = true;
                _minDrop = '> 2% Drop';
                _valuationShiftsOn = true;
                _availabilityOn = true;
                _newCompOn = false;
                _reanalysisDueOn = true;
                _pushChannel = true;
                _emailChannel = true;
                _smsChannel = false;
              });
            },
            child: Text(
              tr(
                'Reset to Default Smart Thresholds',
                'استعادة الحدود الذكية الافتراضية',
              ),
              style: AqariTypography.labelLg.copyWith(
                color: AqariColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
