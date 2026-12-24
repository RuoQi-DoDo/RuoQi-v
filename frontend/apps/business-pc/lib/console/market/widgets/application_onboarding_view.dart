// 应用市场：订阅申请流程子视图。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';
import '../../workspace_store.dart';
import '../models/market_app.dart';

const _onboardingSteps = ['合作身份', '企业资料申请', '业务联系人', '业务准入审核'];

/// 直接占用控制台右侧内容区，左侧导航保持可见。
class ApplicationOnboardingView extends StatefulWidget {
  const ApplicationOnboardingView({
    super.key,
    required this.app,
    required this.qualifications,
    required this.onExit,
    required this.onSubmitted,
  });

  final MarketApp app;
  final List<BusinessQualificationRecord> qualifications;
  final VoidCallback onExit;
  final ValueChanged<BusinessApplicationDraft> onSubmitted;

  @override
  State<ApplicationOnboardingView> createState() =>
      _ApplicationOnboardingViewState();
}

class _ApplicationOnboardingViewState extends State<ApplicationOnboardingView> {
  final _entryName = TextEditingController();
  final _contactName = TextEditingController();
  final _contactEmail = TextEditingController();
  final _contactPhone = TextEditingController();
  late final Map<String, TextEditingController> _appFieldControllers;

  int _step = 0;
  bool _submitted = false;
  String _cooperationIdentity = '商家';
  BusinessQualificationRecord? _selectedQualification;
  String? _entryNameError;
  String? _contactNameError;
  String? _contactEmailError;
  String? _contactPhoneError;

  @override
  void initState() {
    super.initState();
    _appFieldControllers = {
      for (final field in widget.app.applicationFields)
        field.label: TextEditingController(text: field.initialValue),
    };
    final approved = _approvedQualifications;
    if (approved.isNotEmpty) {
      _selectedQualification = approved.first;
      _entryName.text = _suggestEntryName(approved.first);
    }
  }

  @override
  void dispose() {
    _entryName.dispose();
    _contactName.dispose();
    _contactEmail.dispose();
    _contactPhone.dispose();
    for (final controller in _appFieldControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<BusinessQualificationRecord> get _approvedQualifications {
    return widget.qualifications
        .where((record) => record.status == '审核通过')
        .toList(growable: false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ColoredBox(
      color: theme.colorScheme.surface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeader(context),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(32, 0, 32, 32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildSteps(context),
                        const SizedBox(height: RuQiSpacing.lg),
                        AnimatedSwitcher(
                          duration: RuQiMotion.resolve(
                            context,
                            RuQiMotion.normal,
                          ),
                          child: KeyedSubtree(
                            key: ValueKey(_step),
                            child: _buildStepContent(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                _buildFooter(context),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 18, 32, 18),
      child: Row(
        children: [
          IconButton(
            key: const ValueKey('market-onboarding-back'),
            tooltip: '返回应用市场',
            onPressed: widget.onExit,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: RuQiSpacing.xs),
          Expanded(
            child: Text(
              '申请订阅 ${widget.app.name}',
              style: zh(
                theme.textTheme.headlineMedium!.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSteps(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (final (index, label) in _onboardingSteps.indexed) ...[
            _StepPill(
              label: '${index + 1}. $label',
              active: index == _step,
              onTap: () => setState(() => _step = index),
            ),
            if (index != _onboardingSteps.length - 1)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Icon(
                  Icons.chevron_right_rounded,
                  size: 18,
                  color: accountMuted(context),
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _buildStepContent(BuildContext context) {
    return switch (_step) {
      0 => _buildIdentityStep(context),
      1 => _buildEnterpriseStep(context),
      2 => _buildContactStep(context),
      _ => _buildReviewStep(context),
    };
  }

  Widget _buildIdentityStep(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountSectionTitle(
                title: '合作身份',
                description: '确认本次申请订阅的应用与本次合作身份。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              Container(
                padding: const EdgeInsets.all(RuQiSpacing.md),
                decoration: BoxDecoration(
                  color: widget.app.color.withValues(alpha: 0.07),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: widget.app.color.withValues(alpha: 0.2),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: widget.app.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        widget.app.icon,
                        color: widget.app.color,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.md),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.app.name,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            widget.app.description,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: accountMuted(context),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: RuQiSpacing.md),
                    AccountStatusDot(
                      label: widget.app.status,
                      color: widget.app.authorized
                          ? accountGreen
                          : context.accountPrimary,
                      filled: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: RuQiSpacing.lg),
              RuQiSelectField<String>(
                key: const ValueKey('market-onboarding-identity'),
                value: _cooperationIdentity,
                label: '合作身份',
                isRequired: true,
                options: const [
                  RuQiSelectOption(value: '商家', label: '商家'),
                  RuQiSelectOption(value: '服务商', label: '服务商'),
                  RuQiSelectOption(value: '合作伙伴', label: '合作伙伴'),
                ],
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _cooperationIdentity = value);
                  }
                },
              ),
              const SizedBox(height: RuQiSpacing.xs),
              Text(
                '选择合作身份后，平台将匹配对应的准入要求。',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: accountMuted(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AccountSectionTitle(
                title: '${widget.app.name} 申请信息',
                description: '用于该应用的业务准入审核和后续配置。',
              ),
              const SizedBox(height: RuQiSpacing.lg),
              for (final (index, field)
                  in widget.app.applicationFields.indexed) ...[
                RuQiTextField(
                  key: ValueKey('market-onboarding-field-$index'),
                  controller: _appFieldControllers[field.label],
                  label: field.label,
                  isRequired: true,
                ),
                if (index != widget.app.applicationFields.length - 1)
                  const SizedBox(height: RuQiSpacing.md),
              ],
              const SizedBox(height: RuQiSpacing.lg),
              const _NoticeBanner(
                message: '订阅申请提交后，平台将根据企业资质、合作身份与业务能力完成准入审核。',
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildEnterpriseStep(BuildContext context) {
    final approved = _approvedQualifications;
    final selected = _selectedQualification;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AccountPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountSectionTitle(
                title: '订阅信息',
                description: '用于应用市场展示和后续审核识别。',
              ),
              const SizedBox(height: RuQiSpacing.md),
              RuQiTextField(
                key: const ValueKey('market-onboarding-entry-name'),
                controller: _entryName,
                label: '订阅名称',
                isRequired: true,
                helperText: '选择企业资质后会自动生成建议订阅名称，也可以手动修改',
                errorText: _entryNameError,
                onChanged: (_) {
                  if (_entryNameError != null) {
                    setState(() => _entryNameError = null);
                  }
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountSectionTitle(
                title: '企业资质来源',
                description: '选择当前账号下审核通过的企业资质。',
              ),
              const SizedBox(height: RuQiSpacing.md),
              if (approved.isEmpty)
                const _NoticeBanner(
                  message: '暂无可选的企业资质，请先前往资质管理提交资质并等待审核通过。',
                  tone: _NoticeTone.warning,
                )
              else
                RuQiSelectField<BusinessQualificationRecord>(
                  key: const ValueKey('market-onboarding-qualification'),
                  value: selected ?? approved.first,
                  label: '选择已有资质',
                  isRequired: true,
                  options: [
                    for (final record in approved)
                      RuQiSelectOption(
                        value: record,
                        label:
                            '${record.companyName} · '
                            '${record.registrationNumber}',
                      ),
                  ],
                  onChanged: (record) {
                    if (record == null) return;
                    setState(() {
                      _selectedQualification = record;
                      _entryName.text = _suggestEntryName(record);
                      _entryNameError = null;
                    });
                  },
                ),
            ],
          ),
        ),
        const SizedBox(height: RuQiSpacing.md),
        AccountPanel(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const AccountSectionTitle(
                title: '企业主体',
                description: '展示本次申请使用的企业资质信息。',
              ),
              const SizedBox(height: RuQiSpacing.sm),
              if (selected == null)
                const _NoticeBanner(
                  message: '请先选择一条已有企业资质，选择后将展示企业主体信息。',
                  tone: _NoticeTone.warning,
                )
              else ...[
                _EnterpriseDetailRow(
                  label: '企业法定名称',
                  value: selected.companyName,
                ),
                _EnterpriseDetailRow(
                  label: '注册编号',
                  value: selected.registrationNumber,
                ),
                _EnterpriseDetailRow(
                  label: '法定代表人',
                  value: selected.legalRepresentative,
                ),
                _EnterpriseDetailRow(
                  label: '证件类型',
                  value: selected.documentType,
                ),
                _EnterpriseDetailRow(
                  label: '证件号码',
                  value: selected.maskedDocumentNumber,
                ),
                _EnterpriseDetailRow(label: '证件有效期', value: selected.validity),
                const _EnterpriseDetailRow(
                  label: '资质状态',
                  value: '审核通过',
                  valueColor: accountGreen,
                  showDivider: false,
                ),
                const SizedBox(height: RuQiSpacing.md),
                const _NoticeBanner(
                  message: '已加载账号下审核通过的企业资质，无需重复上传证明文件。',
                  tone: _NoticeTone.success,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildContactStep(BuildContext context) {
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountSectionTitle(
            title: '业务联系人',
            description: '用于业务准入审核、合同沟通和合作通知。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          RuQiTextField(
            key: const ValueKey('market-onboarding-contact-name'),
            controller: _contactName,
            label: '联系人姓名',
            isRequired: true,
            errorText: _contactNameError,
            onChanged: (_) {
              if (_contactNameError != null) {
                setState(() => _contactNameError = null);
              }
            },
          ),
          const SizedBox(height: RuQiSpacing.md),
          RuQiTextField(
            key: const ValueKey('market-onboarding-contact-email'),
            controller: _contactEmail,
            label: '工作邮箱',
            isRequired: true,
            keyboardType: TextInputType.emailAddress,
            errorText: _contactEmailError,
            onChanged: (_) {
              if (_contactEmailError != null) {
                setState(() => _contactEmailError = null);
              }
            },
          ),
          const SizedBox(height: RuQiSpacing.md),
          RuQiTextField(
            key: const ValueKey('market-onboarding-contact-phone'),
            controller: _contactPhone,
            label: '联系电话',
            isRequired: true,
            keyboardType: TextInputType.phone,
            errorText: _contactPhoneError,
            onChanged: (_) {
              if (_contactPhoneError != null) {
                setState(() => _contactPhoneError = null);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep(BuildContext context) {
    final theme = Theme.of(context);
    final submitted = _submitted;
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: accountOrange.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: const Icon(
                  Icons.fact_check_outlined,
                  color: accountOrange,
                  size: 23,
                ),
              ),
            ],
          ),
          const SizedBox(height: RuQiSpacing.md),
          Text(
            submitted ? '准入审核已提交' : '业务准入审核',
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            submitted
                ? '平台正在核验企业资质、合作身份与拟开展业务是否匹配；'
                      '审核通过后，请在应用市场中完成应用授权。'
                : '请确认企业资料、业务联系人及应用申请信息准确无误；'
                      '提交后平台将进行业务准入审核。',
            style: theme.textTheme.bodySmall?.copyWith(
              color: accountMuted(context),
              height: 1.6,
            ),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          const Divider(height: 1),
          _EnterpriseDetailRow(
            label: '当前状态',
            value: submitted ? '业务准入审核中' : '待提交',
            valueColor: accountOrange,
          ),
          const _EnterpriseDetailRow(
            label: '审核内容',
            value: '企业资质、合作身份与拟开展业务的匹配性',
          ),
          _EnterpriseDetailRow(label: '订阅应用', value: widget.app.name),
          _EnterpriseDetailRow(
            label: '订阅名称',
            value: _entryName.text.trim().isEmpty
                ? '未填写'
                : _entryName.text.trim(),
          ),
          _EnterpriseDetailRow(
            label: '企业主体',
            value: _selectedQualification?.companyName ?? '未选择企业资质',
          ),
          _EnterpriseDetailRow(label: '合作身份', value: _cooperationIdentity),
          for (final field in widget.app.applicationFields)
            _EnterpriseDetailRow(
              label: field.label,
              value: _appFieldControllers[field.label]?.text.trim() ?? '',
            ),
          _EnterpriseDetailRow(
            label: '联系人',
            value: _contactName.text.trim().isEmpty
                ? '未填写'
                : _contactName.text.trim(),
            showDivider: false,
          ),
          const SizedBox(height: RuQiSpacing.lg),
          _NoticeBanner(
            message: submitted
                ? '审核结果将通过站内动态和业务联系人邮箱通知。'
                : '提交前仍可点击上方步骤返回修改对应信息。',
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    final primaryStyle = FilledButton.styleFrom(
      backgroundColor: context.accountPrimary,
      foregroundColor: theme.colorScheme.onPrimary,
      minimumSize: const Size(112, 44),
      padding: const EdgeInsets.symmetric(horizontal: 24),
      shape: const StadiumBorder(),
      textStyle: theme.textTheme.bodyMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),
    );
    final outlineStyle = OutlinedButton.styleFrom(
      foregroundColor: theme.colorScheme.onSurface,
      minimumSize: const Size(96, 44),
      padding: const EdgeInsets.symmetric(horizontal: 22),
      side: BorderSide(color: theme.colorScheme.outline),
      shape: const StadiumBorder(),
    );
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 12, 32, 24),
      child: Row(
        children: [
          if (_step > 0)
            OutlinedButton(
              key: const ValueKey('market-onboarding-previous'),
              onPressed: _goPrevious,
              style: outlineStyle,
              child: const Text('上一步'),
            ),
          const Spacer(),
          FilledButton(
            key: const ValueKey('market-onboarding-next'),
            onPressed: _goNext,
            style: primaryStyle,
            child: Text(
              _step == 3
                  ? _submitted
                        ? '完成并返回应用市场'
                        : '提交申请'
                  : '下一步',
            ),
          ),
        ],
      ),
    );
  }

  void _goPrevious() {
    if (_step == 0) return;
    setState(() => _step--);
  }

  void _goNext() {
    FocusScope.of(context).unfocus();
    switch (_step) {
      case 0:
        if (!_validateApplicationBasics()) return;
        setState(() => _step = 1);
      case 1:
        if (!_validateApplicationBasics()) return;
        setState(() => _step = 2);
      case 2:
        if (!_validateContact()) return;
        setState(() {
          _submitted = true;
          _step = 3;
        });
      case 3:
        if (_submitted) {
          widget.onSubmitted(_buildApplicationDraft());
        } else {
          _submitFromReview();
        }
    }
  }

  bool _validateApplicationBasics() {
    if (_appFieldControllers.values.any(
      (controller) => controller.text.trim().isEmpty,
    )) {
      showAccountToast(context, '请完善${widget.app.name}申请信息');
      return false;
    }
    if (_entryName.text.trim().isEmpty) {
      setState(() => _entryNameError = '请输入订阅名称');
      showAccountToast(context, '请输入订阅名称');
      return false;
    }
    if (_selectedQualification == null) {
      showAccountToast(context, '请先选择一条审核通过的企业资质');
      return false;
    }
    return true;
  }

  void _submitFromReview() {
    if (!_validateApplicationBasics()) {
      setState(() => _step = 1);
      return;
    }
    if (!_validateContact()) {
      setState(() => _step = 2);
      return;
    }
    setState(() => _submitted = true);
  }

  BusinessApplicationDraft _buildApplicationDraft() {
    final qualification = _selectedQualification!;
    return BusinessApplicationDraft(
      appId: widget.app.id,
      appName: widget.app.name,
      entryName: _entryName.text.trim(),
      cooperationIdentity: _cooperationIdentity,
      qualificationId: qualification.id,
      companyName: qualification.companyName,
      registrationNumber: qualification.registrationNumber,
      contactName: _contactName.text.trim(),
      contactEmail: _contactEmail.text.trim(),
      contactPhone: _contactPhone.text.trim(),
      appFields: {
        for (final field in widget.app.applicationFields)
          field.label: _appFieldControllers[field.label]?.text.trim() ?? '',
      },
    );
  }

  String _suggestEntryName(BusinessQualificationRecord record) {
    final companyKey = record.companyName
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
        .replaceAll(RegExp(r'^-+|-+$'), '');
    return '${widget.app.id}-$companyKey';
  }

  bool _validateContact() {
    final name = _contactName.text.trim();
    final email = _contactEmail.text.trim();
    final phone = _contactPhone.text.trim();
    final emailValid = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email);
    setState(() {
      _contactNameError = name.isEmpty ? '请输入联系人姓名' : null;
      _contactEmailError = email.isEmpty
          ? '请输入工作邮箱'
          : !emailValid
          ? '请输入有效的工作邮箱'
          : null;
      _contactPhoneError = phone.isEmpty ? '请输入联系电话' : null;
    });
    final valid =
        _contactNameError == null &&
        _contactEmailError == null &&
        _contactPhoneError == null;
    if (!valid) {
      showAccountToast(context, '请完善业务联系人信息');
    }
    return valid;
  }
}

class _StepPill extends StatelessWidget {
  const _StepPill({required this.label, required this.active, this.onTap});

  final String label;
  final bool active;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foreground = active
        ? theme.colorScheme.onPrimary
        : theme.colorScheme.onSurface;
    return Material(
      color: active ? context.accountPrimary : accountPanelColor(context),
      shape: StadiumBorder(
        side: BorderSide(
          color: active
              ? context.accountPrimary
              : theme.colorScheme.outlineVariant,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: foreground,
                  fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EnterpriseDetailRow extends StatelessWidget {
  const _EnterpriseDetailRow({
    required this.label,
    required this.value,
    this.valueColor,
    this.showDivider = true,
  });

  final String label;
  final String value;
  final Color? valueColor;
  final bool showDivider;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: showDivider
          ? BoxDecoration(
              border: Border(
                bottom: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
            )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: accountMuted(context),
              ),
            ),
          ),
          const SizedBox(width: RuQiSpacing.lg),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: valueColor ?? theme.colorScheme.onSurface,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum _NoticeTone { info, success, warning }

class _NoticeBanner extends StatelessWidget {
  const _NoticeBanner({required this.message, this.tone = _NoticeTone.info});

  final String message;
  final _NoticeTone tone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = switch (tone) {
      _NoticeTone.success => accountGreen,
      _NoticeTone.warning => accountOrange,
      _NoticeTone.info => context.accountPrimary,
    };
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.md,
        vertical: RuQiSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.24)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            switch (tone) {
              _NoticeTone.success => Icons.check_circle_outline_rounded,
              _NoticeTone.warning => Icons.warning_amber_rounded,
              _NoticeTone.info => Icons.info_outline_rounded,
            },
            size: 17,
            color: color,
          ),
          const SizedBox(width: RuQiSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
