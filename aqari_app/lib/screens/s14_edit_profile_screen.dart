import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/aqari_supabase_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../utils/aqari_numeric_validator.dart';
import '../widgets/aqari_profile_avatar.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final List<String> _nameParts =
      AqariAppState.instance.currentUserName.trim().split(' ');
  late final TextEditingController _firstNameCtrl = TextEditingController(
    text: _nameParts.isNotEmpty && _nameParts.first.isNotEmpty
        ? _nameParts.first
        : '',
  );
  late final TextEditingController _lastNameCtrl = TextEditingController(
    text: _nameParts.length > 1
        ? _nameParts.sublist(1).join(' ')
        : '',
  );
  late final TextEditingController _dobCtrl = TextEditingController(
    text: AqariAppState.instance.currentUserDob,
  );
  late final TextEditingController _emailCtrl = TextEditingController(
    text: AqariAppState.instance.currentUserEmail,
  );
  late final TextEditingController _phoneCtrl = TextEditingController(
    text: _stripEgyptPrefix(AqariAppState.instance.currentUserPhone),
  );

  late String _gender = AqariAppState.instance.currentUserGender == 'Female'
      ? 'Female'
      : 'Male';
  late String _city = AqariAppState.instance.currentUserCity.isNotEmpty
      ? AqariAppState.instance.currentUserCity
      : 'Cairo';
  String _language = AqariAppState.instance.isArabic ? 'Arabic (Egypt)' : 'English (UK)';
  Uint8List? _draftPhotoBytes = AqariAppState.instance.profilePhotoBytes;
  bool _draftPhotoRemoved = AqariAppState.instance.profilePhotoRemoved;
  bool _isSaving = false;

  static String _stripEgyptPrefix(String raw) {
    final trimmed = raw.trim();
    if (trimmed.startsWith('+20')) {
      return trimmed.substring(3).trim();
    }
    return trimmed;
  }

  Future<void> _pickPhotoFromDevice() async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        imageQuality: 85,
      );
      if (picked == null) return;
      final bytes = await picked.readAsBytes();
      if (!mounted) return;
      setState(() {
        _draftPhotoBytes = bytes;
        _draftPhotoRemoved = false;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            tr(
              'Could not select photo from device: $e',
              'تعذر اختيار الصورة من الجهاز: $e',
            ),
          ),
        ),
      );
    }
  }

  Future<void> _pickDob() async {
    final now = DateTime.now();
    final initial = DateTime(now.year - 28, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1930, 1, 1),
      lastDate: DateTime(now.year - 16, 12, 31),
    );
    if (picked == null || !mounted) return;
    final dd = picked.day.toString().padLeft(2, '0');
    final mm = picked.month.toString().padLeft(2, '0');
    setState(() {
      _dobCtrl.text = '$dd / $mm / ${picked.year}';
    });
  }

  @override
  void dispose() {
    _firstNameCtrl.dispose();
    _lastNameCtrl.dispose();
    _dobCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  void _resetChanges() {
    final st = AqariAppState.instance;
    final parts = st.currentUserName.trim().split(' ');
    setState(() {
      _firstNameCtrl.text = parts.isNotEmpty ? parts.first : '';
      _lastNameCtrl.text = parts.length > 1 ? parts.sublist(1).join(' ') : '';
      _emailCtrl.text = st.currentUserEmail;
      _phoneCtrl.text = _stripEgyptPrefix(st.currentUserPhone);
      _draftPhotoBytes = st.profilePhotoBytes;
      _draftPhotoRemoved = st.profilePhotoRemoved;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          tr(
            'Profile fields reset to saved values.',
            'تمت استعادة البيانات المحفوظة.',
          ),
        ),
      ),
    );
  }

  Future<void> _saveChanges() async {
    if (_isSaving) return;
    final full =
        '${_firstNameCtrl.text.trim()} ${_lastNameCtrl.text.trim()}'.trim();
    final rawPhone = AqariNumericValidator.normalizeDigits(_phoneCtrl.text.trim());
    final phoneErr = AqariNumericValidator.validatePhoneText(rawPhone, required: false);
    if (phoneErr != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(backgroundColor: AqariColors.error, content: Text(phoneErr)),
        );
      return;
    }
    final formattedPhone = rawPhone.isEmpty
        ? ''
        : (rawPhone.startsWith('+') ? rawPhone : '+20 $rawPhone');

    setState(() => _isSaving = true);

    if (_draftPhotoRemoved) {
      AqariAppState.instance.removeProfilePhoto();
    } else if (_draftPhotoBytes != null) {
      AqariAppState.instance.setProfilePhoto(_draftPhotoBytes!);
    }

    final dob = _dobCtrl.text.trim();
    if (_language.startsWith('Arabic')) {
      AqariAppState.instance.setLocale('ar');
    } else if (_language.startsWith('English (UK)')) {
      AqariAppState.instance.setLocale('en');
    }

    AqariAppState.instance.setUserProfile(
      fullName: full.isNotEmpty ? full : null,
      phone: formattedPhone,
      email: _emailCtrl.text.trim().isNotEmpty ? _emailCtrl.text.trim() : null,
      city: _city,
      gender: _gender,
      dob: dob,
      photoRemoved: _draftPhotoRemoved,
    );
    await AqariSupabaseService.instance.updateUserProfile(
      fullName: full.isNotEmpty ? full : AqariAppState.instance.displayName,
      phone: formattedPhone.isNotEmpty ? formattedPhone : null,
      city: _city,
      gender: _gender,
      dob: dob,
      avatarBytes: _draftPhotoRemoved ? null : _draftPhotoBytes,
      photoRemoved: _draftPhotoRemoved,
    );
    if (!mounted) return;
    setState(() => _isSaving = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          backgroundColor: AqariColors.primaryContainer,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          content: Row(
            children: [
              const Icon(
                Icons.check_circle,
                color: AqariColors.secondaryFixed,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  tr(
                    'Profile changes saved & encrypted successfully.',
                    'تم حفظ وتشفير تعديلات الملف الشخصي بنجاح.',
                  ),
                  style: AqariTypography.bodySm.copyWith(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    const List<(String, String)> egyptGovernorates = [
      ('Cairo', 'القاهرة'),
      ('Giza', 'الجيزة'),
      ('Alexandria', 'الإسكندرية'),
      ('Qalyubia', 'القليوبية'),
      ('Port Said', 'بورسعيد'),
      ('Suez', 'السويس'),
      ('Ismailia', 'الإسماعيلية'),
      ('Dakahlia', 'الدقهلية'),
      ('Damietta', 'دمياط'),
      ('Sharqia', 'الشرقية'),
      ('Gharbia', 'الغربية'),
      ('Kafr El Sheikh', 'كفر الشيخ'),
      ('Monufia', 'المنوفية'),
      ('Beheira', 'البحيرة'),
      ('Fayoum', 'الفيوم'),
      ('Beni Suef', 'بني سويف'),
      ('Minya', 'المنيا'),
      ('Asyut', 'أسيوط'),
      ('Sohag', 'سوهاج'),
      ('Qena', 'قنا'),
      ('Luxor', 'الأقصر'),
      ('Aswan', 'أسوان'),
      ('Red Sea', 'البحر الأحمر'),
      ('Matrouh', 'مطروح'),
      ('New Valley', 'الوادي الجديد'),
      ('North Sinai', 'شمال سيناء'),
      ('South Sinai', 'جنوب سيناء'),
    ];
    final List<String> cities = egyptGovernorates.map((e) => e.$1).toList();

    final List<String> languages = [
      'English (UK)',
      'Arabic (Egypt)',
    ];

    String cityLabel(String c) {
      for (final g in egyptGovernorates) {
        if (g.$1 == c) return tr(g.$1, g.$2);
      }
      return tr('Cairo', 'القاهرة');
    }

    String langLabel(String l) {
      switch (l) {
        case 'Arabic (Egypt)':
          return tr('Arabic (Egypt)', 'العربية (مصر)');
        default:
          return tr('English (UK)', 'الإنجليزية (EN)');
      }
    }

    String genderLabel(String g) {
      switch (g) {
        case 'Female':
          return tr('Female', 'أنثى');
        case 'Prefer not to say':
          return tr('Prefer not to say', 'أفضل عدم التحديد');
        default:
          return tr('Male', 'ذكر');
      }
    }

    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, size: 20),
          color: AqariColors.primary,
          onPressed: () => Navigator.of(context).pop(),
        ),
        titleSpacing: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              tr(
                'AQARI | Edit Profile & Verification',
                'عقاري | تعديل الملف والتوثيق',
              ),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
            Text(
              tr(
                'Personal & investor verification profile',
                'الملف الشخصي وتوثيق المستثمر',
              ),
              style: AqariTypography.labelSm.copyWith(
                color: AqariColors.secondary,
              ),
            ),
          ],
        ),
        actions: const [
          Padding(
            padding: EdgeInsetsDirectional.only(end: 16),
            child: AqariProfileAvatar(
              radius: 15,
              navigateToProfileOnTap: false,
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Avatar Card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AqariColors.primaryContainer.withValues(alpha: 0.05),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 46,
                        backgroundColor: AqariColors.primaryContainer,
                        backgroundImage: _draftPhotoBytes != null
                            ? MemoryImage(_draftPhotoBytes!) as ImageProvider
                            : (!_draftPhotoRemoved &&
                                    AqariAppState.instance.currentUserAvatarUrl
                                        .trim()
                                        .isNotEmpty
                                ? NetworkImage(
                                    AqariAppState.instance.currentUserAvatarUrl
                                        .trim(),
                                  )
                                : null),
                        child: (_draftPhotoBytes == null &&
                                (_draftPhotoRemoved ||
                                    AqariAppState.instance.currentUserAvatarUrl
                                        .trim()
                                        .isEmpty))
                            ? const Icon(
                                Icons.person,
                                size: 42,
                                color: AqariColors.secondaryFixed,
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: _pickPhotoFromDevice,
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: AqariColors.secondary,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: AqariColors.surfaceContainerLowest,
                                width: 2,
                              ),
                            ),
                            child: const Icon(
                              Icons.camera_alt_outlined,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _pickPhotoFromDevice,
                        icon: const Icon(Icons.photo_camera_outlined, size: 16),
                        label: Text(tr('Change Photo', 'تغيير الصورة')),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AqariColors.primaryContainer,
                          side: const BorderSide(
                            color: AqariColors.outlineVariant,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      TextButton(
                        onPressed: () => setState(() {
                          _draftPhotoBytes = null;
                          _draftPhotoRemoved = true;
                        }),
                        child: Text(
                          tr('Remove', 'حذف'),
                          style: AqariTypography.labelMd.copyWith(
                            color: AqariColors.error,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    tr(
                      'JPG, PNG or WEBP under 5MB. Recommended square 800×800px.',
                      'ملف JPG أو PNG أو WEBP بحجم أقل من 5 ميجابايت (يفضل 800×800 بكسل).',
                    ),
                    style: AqariTypography.bodySm.copyWith(
                      color: AqariColors.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Personal Information
            Text(
              tr('Personal Information', 'البيانات الشخصية'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _InputBlock(
                          label: tr('First Name *', 'الاسم الأول *'),
                          controller: _firstNameCtrl,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _InputBlock(
                          label: tr('Last Name *', 'اسم العائلة *'),
                          controller: _lastNameCtrl,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _InputBlock(
                    label: tr(
                      'Date of Birth (Optional)',
                      'تاريخ الميلاد (اختياري)',
                    ),
                    controller: _dobCtrl,
                    suffixIcon: Icons.calendar_today_outlined,
                    readOnly: true,
                    onTap: _pickDob,
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tr('Gender', 'النوع'),
                    style: AqariTypography.labelMd.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: ['Male', 'Female']
                        .map(
                          (g) => Expanded(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 3,
                              ),
                              child: GestureDetector(
                                onTap: () => setState(() => _gender = g),
                                child: Container(
                                  height: 40,
                                  alignment: Alignment.center,
                                  decoration: BoxDecoration(
                                    color: _gender == g
                                        ? AqariColors.primaryContainer
                                        : AqariColors.surfaceContainerLow,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    genderLabel(g),
                                    style: AqariTypography.labelSm.copyWith(
                                      color: _gender == g
                                          ? Colors.white
                                          : AqariColors.onSurfaceVariant,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tr(
                      'City of Primary Residence',
                      'مدينة الإقامة الأساسية',
                    ),
                    style: AqariTypography.labelMd.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _city,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AqariColors.surfaceContainerLow,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: cities
                        .map(
                          (c) => DropdownMenuItem(
                            value: c,
                            child: Text(cityLabel(c)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _city = v);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Contact & Verification
            Text(
              tr('Contact & Verification', 'بيانات التواصل والتوثيق'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Email Address', 'البريد الإلكتروني'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.primary,
                        ),
                      ),
                      const _VerifiedPill(),
                    ],
                  ),
                  const SizedBox(height: 6),
                  TextFormField(
                    controller: _emailCtrl,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AqariColors.surfaceContainerLow,
                      prefixIcon: const Icon(Icons.email_outlined, size: 18),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        tr('Mobile Phone Number', 'رقم الهاتف المحمول'),
                        style: AqariTypography.labelMd.copyWith(
                          color: AqariColors.primary,
                        ),
                      ),
                      if (AqariAppState.instance.currentUserPhone.trim().isNotEmpty)
                        const _VerifiedPill(),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Container(
                        height: 48,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: AqariColors.surfaceContainerLow,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          '🇪🇬 +20',
                          style: AqariTypography.labelLg.copyWith(
                            color: AqariColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: TextFormField(
                          controller: _phoneCtrl,
                          keyboardType: TextInputType.phone,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            errorText: AqariNumericValidator.validatePhoneText(
                              _phoneCtrl.text,
                              required: false,
                            ),
                            hintText: tr('Enter mobile number', 'أدخل رقم الموبايل'),
                            filled: true,
                            fillColor: AqariColors.surfaceContainerLow,
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: AqariNumericValidator.validatePhoneText(
                                        _phoneCtrl.text,
                                        required: false,
                                      ) !=
                                      null
                                  ? const BorderSide(
                                      color: AqariColors.error,
                                      width: 1.5,
                                    )
                                  : BorderSide.none,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),

            // Preferences
            Text(
              tr('Preferences', 'التفضيلات'),
              style: AqariTypography.headlineSm.copyWith(
                color: AqariColors.primary,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    tr('Preferred Language', 'اللغة المفضلة'),
                    style: AqariTypography.labelMd.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  DropdownButtonFormField<String>(
                    initialValue: _language,
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: AqariColors.surfaceContainerLow,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    items: languages
                        .map(
                          (l) => DropdownMenuItem(
                            value: l,
                            child: Text(langLabel(l)),
                          ),
                        )
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => _language = v);
                    },
                  ),
                  const SizedBox(height: 14),
                  Text(
                    tr('Default Currency Display', 'العملة الافتراضية للعرض'),
                    style: AqariTypography.labelMd.copyWith(
                      color: AqariColors.primary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerHigh,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          tr('Egyptian Pound (EGP)', 'الجنيه المصري (ج.م)'),
                          style: AqariTypography.bodyMd.copyWith(
                            color: AqariColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const Icon(
                          Icons.lock_outline,
                          size: 16,
                          color: AqariColors.outline,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),

            // CTA Buttons
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AqariColors.primaryContainer,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: _saveChanges,
                child: Text(
                  tr('Save Changes', 'حفظ التغييرات'),
                  style: AqariTypography.labelLg.copyWith(color: Colors.white),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AqariColors.primary,
                      side: const BorderSide(color: AqariColors.outlineVariant),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: _resetChanges,
                    child: Text(tr('Reset Changes', 'استعادة القيم')),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: TextButton(
                    style: TextButton.styleFrom(
                      foregroundColor: AqariColors.onSurfaceVariant,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(tr('Cancel', 'إلغاء')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock_outline,
                  size: 14,
                  color: AqariColors.secondary,
                ),
                const SizedBox(width: 6),
                Text(
                  tr(
                    '256-Bit Encrypted Data • AQARI KYC Standard',
                    'بيانات مشفرة 256-Bit • معيار توثيق عقاري',
                  ),
                  style: AqariTypography.labelSm.copyWith(
                    color: AqariColors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InputBlock extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final IconData? suffixIcon;
  final bool readOnly;
  final VoidCallback? onTap;

  const _InputBlock({
    required this.label,
    required this.controller,
    this.suffixIcon,
    this.readOnly = false,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AqariTypography.labelMd.copyWith(color: AqariColors.primary),
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          onTap: onTap,
          decoration: InputDecoration(
            filled: true,
            fillColor: AqariColors.surfaceContainerLow,
            suffixIcon: suffixIcon != null
                ? (onTap != null
                    ? IconButton(
                        onPressed: onTap,
                        icon: Icon(
                          suffixIcon,
                          size: 18,
                          color: AqariColors.secondary,
                        ),
                      )
                    : Icon(suffixIcon, size: 18, color: AqariColors.secondary))
                : null,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
          ),
        ),
      ],
    );
  }
}

class _VerifiedPill extends StatelessWidget {
  const _VerifiedPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AqariColors.emeraldBg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.verified,
            size: 12,
            color: AqariColors.emeraldText,
          ),
          const SizedBox(width: 4),
          Text(
            tr('Verified', 'موثق'),
            style: AqariTypography.labelSm.copyWith(
              color: AqariColors.emeraldText,
            ),
          ),
        ],
      ),
    );
  }
}
