import 'package:flutter/material.dart';
import '../config/aqari_ai_config.dart';
import '../services/aqari_ai_chat_service.dart';
import '../state/aqari_app_state.dart';
import '../theme/aqari_theme.dart';
import '../widgets/aqari_bottom_nav.dart';
import '../widgets/aqari_profile_avatar.dart';

class AqariAiChatbotScreen extends StatefulWidget {
  const AqariAiChatbotScreen({super.key});

  @override
  State<AqariAiChatbotScreen> createState() => _AqariAiChatbotScreenState();
}

class _AqariAiChatbotScreenState extends State<AqariAiChatbotScreen> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<AqariChatMessage> _messages = [];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    // Pre-warm registered AQARI DB & knowledge files.
    AqariAiChatService.instance.loadKnowledgeBase();
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> _sendMessage([String? presetPrompt]) async {
    final text = (presetPrompt ?? _inputController.text).trim();
    if (text.isEmpty || _isLoading) return;

    if (presetPrompt == null) {
      _inputController.clear();
    }

    final historySnapshot = List<AqariChatMessage>.from(_messages);
    setState(() {
      _messages.add(
        AqariChatMessage(
          isUser: true,
          text: text,
          timestamp: DateTime.now(),
        ),
      );
      _isLoading = true;
    });
    _scrollToBottom();

    try {
      final reply = await AqariAiChatService.instance.sendMessageWithFallback(
        history: historySnapshot,
        userMessage: text,
        isArabic: AqariAppState.instance.isArabic,
      );
      if (!mounted) return;
      setState(() {
        _messages.add(
          AqariChatMessage(
            isUser: false,
            text: reply,
            timestamp: DateTime.now(),
          ),
        );
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _messages.add(
          AqariChatMessage(
            isUser: false,
            isError: true,
            text: tr(
              'Unable to reach OpenRouter right now (${e.toString().replaceFirst('Exception: ', '')}). Check your internet connection and try again.',
              'تعذر الاتصال بخدمة OpenRouter حاليًا (${e.toString().replaceFirst('Exception: ', '')}). تحقق من اتصال الإنترنت وحاول مرة أخرى.',
            ),
            timestamp: DateTime.now(),
          ),
        );
        _isLoading = false;
      });
    }
    _scrollToBottom();
  }

  String _formatTime(DateTime t) {
    final h = t.hour.toString().padLeft(2, '0');
    final m = t.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AqariColors.surface,
      appBar: AppBar(
        backgroundColor: AqariColors.surface.withValues(alpha: 0.92),
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: AqariColors.primaryContainer,
          ),
          onPressed: () => aqariNavigateBack(
            context,
            fallbackRoute: AqariAppState.instance.homeRouteForRole,
          ),
        ),
        titleSpacing: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                color: AqariColors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.smart_toy,
                size: 19,
                color: AqariColors.surface,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          tr('Aqari Assistant', 'مساعد عقاري'),
                          overflow: TextOverflow.ellipsis,
                          style: AqariTypography.headlineSm,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: AqariColors.emeraldBg,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const CircleAvatar(
                              radius: 3,
                              backgroundColor: AqariColors.emeraldText,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              tr('Online', 'متصل'),
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w600,
                                color: AqariColors.emeraldText,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  Text(
                    tr(
                      'AQARI Database & Knowledge AI',
                      'مساعد ذكي مرتبط بقاعدة بيانات عقاري',
                    ),
                    style: AqariTypography.labelSm,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          if (_messages.isNotEmpty)
            IconButton(
              tooltip: tr('Clear chat', 'مسح المحادثة'),
              icon: const Icon(
                Icons.delete_sweep_outlined,
                color: AqariColors.onSurfaceVariant,
              ),
              onPressed: _isLoading
                  ? null
                  : () => setState(() => _messages.clear()),
            ),
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 16, start: 8),
            child: AqariProfileAvatar(radius: 16),
          ),
        ],
      ),
      body: Column(
        children: [
          // Live Chat Area (grounded strictly in AQARI DB & knowledge files)
          Expanded(
            child: ListView(
              controller: _scrollController,
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
              children: [
                // Brand Watermark & Verified Source Pill
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Image.asset(
                      'assets/images/logo.png',
                      height: 24,
                      fit: BoxFit.contain,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AqariColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        children: [
                          const CircleAvatar(
                            radius: 3,
                            backgroundColor: AqariColors.emeraldText,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            tr(
                              'AQARI DB • ${AqariAiConfig.knowledgeFiles.length} Files',
                              'قاعدة عقاري • ${AqariAiConfig.knowledgeFiles.length} ملفات',
                            ),
                            style: AqariTypography.labelSm,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (_messages.isEmpty) _buildWelcomeIntro() else ..._buildMessageList(),

                if (_isLoading) ...[
                  const SizedBox(height: 12),
                  _buildTypingIndicator(),
                ],
              ],
            ),
          ),

          // Pinned Input Dock
          Container(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
            decoration: BoxDecoration(
              color: AqariColors.surface.withValues(alpha: 0.96),
              boxShadow: [
                BoxShadow(
                  color: AqariColors.primaryContainer.withValues(alpha: 0.06),
                  blurRadius: 16,
                  offset: const Offset(0, -6),
                ),
              ],
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
                    decoration: BoxDecoration(
                      color: AqariColors.surfaceContainerLowest,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            enabled: !_isLoading,
                            onSubmitted: (_) => _sendMessage(),
                            style: AqariTypography.bodyMd,
                            decoration: InputDecoration(
                              hintText: tr(
                                'Ask about AQARI listings, prices, plans, or DB...',
                                'اسأل عن عقارات عقاري أو الأسعار أو خطط السداد...',
                              ),
                              hintStyle: const TextStyle(
                                color: AqariColors.onSurfaceVariant,
                                fontSize: 13,
                              ),
                              border: InputBorder.none,
                              isDense: true,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: _isLoading ? null : () => _sendMessage(),
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: _isLoading
                                  ? AqariColors.outline
                                  : AqariColors.primaryContainer,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.send,
                              size: 18,
                              color: AqariColors.secondaryFixed,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.verified_user_outlined,
                        size: 13,
                        color: AqariColors.secondary,
                      ),
                      const SizedBox(width: 5),
                      Flexible(
                        child: Text(
                          tr(
                            'Answers are strictly grounded in AQARI Database & knowledge files',
                            'الإجابات تعتمد حصريًا على قاعدة بيانات عقاري والملفات المسجلة فقط',
                          ),
                          style: AqariTypography.labelSm,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWelcomeIntro() {
    final prompts = [
      (
        icon: Icons.villa_outlined,
        label: tr(
          'What are the details & price of The Palm Sanctuary Villa?',
          'ما تفاصيل وسعر فيلا ذا بالم سانكتشواري؟',
        ),
      ),
      (
        icon: Icons.payments_outlined,
        label: tr(
          'Which AQARI properties offer 8-year installments or cash discounts?',
          'ما العقارات التي توفر تقسيط 8 سنوات أو خصم كاش في عقاري؟',
        ),
      ),
      (
        icon: Icons.analytics_outlined,
        label: tr(
          'Compare New Cairo vs Sheikh Zayed EGP/m² benchmarks',
          'قارن سعر المتر الاسترشادي بين القاهرة الجديدة والشيخ زايد',
        ),
      ),
      (
        icon: Icons.account_circle_outlined,
        label: tr(
          'What can the unified Buyer & Property Owner account do?',
          'ما هي صلاحيات الحساب الموحد للمشتري ومالك العقار؟',
        ),
      ),
    ];

    return Container(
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
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AqariColors.secondaryFixed,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 18,
                  color: AqariColors.primaryContainer,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      tr(
                        'AQARI Database Assistant',
                        'مساعد قاعدة بيانات عقاري',
                      ),
                      style: AqariTypography.labelLg,
                    ),
                    Text(
                      tr(
                        'Ask anything about verified properties, schema data, benchmarks, and payment plans.',
                        'اسأل أي سؤال حول العقارات الموثقة، خطط السداد، التقييمات، أو بيانات النظام.',
                      ),
                      style: AqariTypography.bodySm,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: prompts
                .map(
                  (p) => ActionChip(
                    avatar: Icon(p.icon, size: 15, color: AqariColors.secondary),
                    label: Text(p.label, style: AqariTypography.labelSm),
                    backgroundColor: AqariColors.surfaceContainerLow,
                    side: BorderSide.none,
                    onPressed: () => _sendMessage(p.label),
                  ),
                )
                .toList(),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildMessageList() {
    return _messages.map((msg) {
      if (msg.isUser) {
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Align(
            alignment: AlignmentDirectional.centerEnd,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Container(
                  constraints: const BoxConstraints(maxWidth: 310),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: const BoxDecoration(
                    color: AqariColors.primaryContainer,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(16),
                      topRight: Radius.circular(16),
                      bottomLeft: Radius.circular(16),
                      bottomRight: Radius.circular(4),
                    ),
                  ),
                  child: Text(
                    msg.text,
                    style: AqariTypography.bodyMd.copyWith(
                      color: AqariColors.onPrimary,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formatTime(msg.timestamp),
                  style: AqariTypography.labelSm,
                ),
              ],
            ),
          ),
        );
      }

      return Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: msg.isError
                      ? AqariColors.errorContainer
                      : AqariColors.primaryContainer,
                  child: Icon(
                    msg.isError ? Icons.error_outline : Icons.smart_toy,
                    size: 13,
                    color: msg.isError ? AqariColors.error : Colors.white,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  tr('AQARI Assistant', 'مساعد عقاري'),
                  style: AqariTypography.labelMd,
                ),
                const SizedBox(width: 6),
                Text(
                  _formatTime(msg.timestamp),
                  style: AqariTypography.labelSm,
                ),
              ],
            ),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: msg.isError
                    ? AqariColors.errorContainer.withValues(alpha: 0.35)
                    : AqariColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(14),
              ),
              child: SelectableText(
                msg.text,
                style: AqariTypography.bodyMd.copyWith(
                  color: msg.isError
                      ? AqariColors.error
                      : AqariColors.onSurface,
                ),
              ),
            ),
          ],
        ),
      );
    }).toList();
  }

  Widget _buildTypingIndicator() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AqariColors.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AqariColors.secondary,
            ),
          ),
          const SizedBox(width: 10),
          Text(
            tr(
              'Querying AQARI Database & Knowledge Base...',
              'جارٍ البحث في قاعدة بيانات عقاري...',
            ),
            style: AqariTypography.bodySm,
          ),
        ],
      ),
    );
  }
}
