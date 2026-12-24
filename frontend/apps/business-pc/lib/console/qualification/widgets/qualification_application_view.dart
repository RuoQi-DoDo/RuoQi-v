// 资质管理：新增企业资质三步申请子视图。
import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

import '../../account_widgets.dart';
import '../../workspace_store.dart';

const _qualificationSteps = ['法人证件', '企业信息', '提交审核'];

class QualificationApplicationView extends StatefulWidget {
  const QualificationApplicationView({
    super.key,
    required this.onBack,
    required this.onSubmitted,
  });

  final VoidCallback onBack;
  final ValueChanged<BusinessQualificationDraft> onSubmitted;

  @override
  State<QualificationApplicationView> createState() =>
      _QualificationApplicationViewState();
}

class _QualificationApplicationViewState
    extends State<QualificationApplicationView> {
  final _legalName = TextEditingController();
  final _documentNumber = TextEditingController();
  final _companyName = TextEditingController();
  final _registrationNumber = TextEditingController();

  int _step = 0;
  String _documentType = 'Ghana Card';
  DateTime? _startDate;
  DateTime? _endDate;
  bool _permanent = false;
  bool _handheldAttached = false;
  bool _frontAttached = false;
  bool _backAttached = false;
  bool _licenseAttached = false;
  bool _confirmed = false;

  @override
  void initState() {
    super.initState();
    _legalName.addListener(_refresh);
    _documentNumber.addListener(_refresh);
    _companyName.addListener(_refresh);
    _registrationNumber.addListener(_refresh);
  }

  @override
  void dispose() {
    _legalName.removeListener(_refresh);
    _documentNumber.removeListener(_refresh);
    _companyName.removeListener(_refresh);
    _registrationNumber.removeListener(_refresh);
    _legalName.dispose();
    _documentNumber.dispose();
    _companyName.dispose();
    _registrationNumber.dispose();
    super.dispose();
  }

  void _refresh() {
    if (mounted) setState(() {});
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
                            child: switch (_step) {
                              0 => _buildLegalStep(context),
                              1 => _buildCompanyStep(context),
                              _ => _buildReviewStep(context),
                            },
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            key: const ValueKey('qualification-back'),
            tooltip: '返回资质管理',
            onPressed: widget.onBack,
            icon: const Icon(Icons.arrow_back_rounded),
          ),
          const SizedBox(width: RuQiSpacing.xs),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '新增资质信息',
                  style: zh(
                    theme.textTheme.headlineMedium!.copyWith(
                      color: theme.colorScheme.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '按步骤填写法人证件、企业信息并提交平台审核。',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: accountMuted(context),
                  ),
                ),
              ],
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
          for (final (index, label) in _qualificationSteps.indexed) ...[
            _QualificationStepPill(
              label: '${index + 1}. $label',
              active: index == _step,
              onTap: () => setState(() => _step = index),
            ),
            if (index != _qualificationSteps.length - 1)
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

  Widget _buildLegalStep(BuildContext context) {
    final theme = Theme.of(context);
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountSectionTitle(
            title: '证件信息（法人）',
            description: '填写法定代表人身份信息并上传完整证件照片。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          RuQiSelectField<String>(
            key: const ValueKey('qualification-document-type'),
            value: _documentType,
            label: '证件类型',
            isRequired: true,
            options: const [
              RuQiSelectOption(value: 'Ghana Card', label: 'Ghana Card'),
              RuQiSelectOption(value: '护照', label: '护照'),
              RuQiSelectOption(value: '驾驶证', label: '驾驶证'),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _documentType = value);
            },
          ),
          const SizedBox(height: RuQiSpacing.md),
          RuQiTextField(
            key: const ValueKey('qualification-legal-name'),
            controller: _legalName,
            label: '法定代表人姓名',
            isRequired: true,
            hintText: '请输入法定代表人姓名',
          ),
          const SizedBox(height: RuQiSpacing.md),
          RuQiTextField(
            key: const ValueKey('qualification-document-number'),
            controller: _documentNumber,
            label: '证件号码',
            isRequired: true,
            hintText: '请输入证件号码',
          ),
          const SizedBox(height: RuQiSpacing.md),
          Text(
            '* 证件有效期',
            style: theme.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: RuQiSpacing.xs),
          _DateRangeField(
            start: _startDate,
            end: _endDate,
            permanent: _permanent,
            onStart: () => _pickDate(start: true),
            onEnd: _permanent ? null : () => _pickDate(start: false),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              key: const ValueKey('qualification-permanent'),
              onTap: () {
                setState(() {
                  _permanent = !_permanent;
                  if (_permanent) _endDate = null;
                });
              },
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Checkbox(
                      value: _permanent,
                      onChanged: (value) {
                        setState(() {
                          _permanent = value ?? false;
                          if (_permanent) _endDate = null;
                        });
                      },
                    ),
                    const Text('长期有效'),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: RuQiSpacing.sm),
          _UploadRequirement(
            title: '手持证件照',
            attached: _handheldAttached,
            uploadKey: const ValueKey('qualification-handheld-upload'),
            sampleIcon: Icons.person_outline_rounded,
            sampleLabel: '手持证件',
            onTap: () => setState(() => _handheldAttached = true),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          _UploadRequirement(
            title: '法定代表人证件正面照',
            attached: _frontAttached,
            uploadKey: const ValueKey('qualification-front-upload'),
            sampleIcon: Icons.badge_outlined,
            sampleLabel: 'ID CARD · FRONT',
            onTap: () => setState(() => _frontAttached = true),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          _UploadRequirement(
            title: '法定代表人证件反面照',
            attached: _backAttached,
            uploadKey: const ValueKey('qualification-back-upload'),
            sampleIcon: Icons.qr_code_2_rounded,
            sampleLabel: 'ID CARD · BACK',
            onTap: () => setState(() => _backAttached = true),
          ),
        ],
      ),
    );
  }

  Widget _buildCompanyStep(BuildContext context) {
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountSectionTitle(
            title: '企业信息',
            description: '填写企业主体信息并上传清晰的营业执照照片。',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          RuQiTextField(
            key: const ValueKey('qualification-company-name'),
            controller: _companyName,
            label: '企业名称',
            isRequired: true,
            hintText: '请输入营业执照上的企业完整名称',
          ),
          const SizedBox(height: RuQiSpacing.md),
          RuQiTextField(
            key: const ValueKey('qualification-registration-number'),
            controller: _registrationNumber,
            label: '注册编号',
            isRequired: true,
            hintText: '请输入统一信用代码或企业注册编号',
          ),
          const SizedBox(height: RuQiSpacing.lg),
          _UploadRequirement(
            title: '企业营业执照',
            attached: _licenseAttached,
            uploadKey: const ValueKey('qualification-license-upload'),
            sampleIcon: Icons.description_outlined,
            sampleLabel: 'BUSINESS LICENSE',
            onTap: () => setState(() => _licenseAttached = true),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewStep(BuildContext context) {
    final theme = Theme.of(context);
    return AccountPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const AccountSectionTitle(
            title: '提交审核',
            description: '请确认以下资质信息无误，提交后将进入平台审核。',
          ),
          const SizedBox(height: RuQiSpacing.sm),
          const Divider(height: 1),
          _ReviewLine(label: '证件类型', value: _documentType),
          _ReviewLine(label: '法定代表人', value: _legalName.text.trim()),
          _ReviewLine(label: '证件号码', value: _documentNumber.text.trim()),
          _ReviewLine(label: '证件有效期', value: _validityLabel),
          _ReviewLine(label: '企业名称', value: _companyName.text.trim()),
          _ReviewLine(label: '注册编号', value: _registrationNumber.text.trim()),
          const _ReviewLine(label: '证件照片', value: '正反面及手持照已完整上传'),
          const _ReviewLine(label: '营业执照', value: '已上传 · 清晰'),
          const SizedBox(height: RuQiSpacing.lg),
          Material(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              key: const ValueKey('qualification-confirm'),
              onTap: () => setState(() => _confirmed = !_confirmed),
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: RuQiSpacing.xs,
                  vertical: RuQiSpacing.xs,
                ),
                child: Row(
                  children: [
                    Checkbox(
                      value: _confirmed,
                      onChanged: (value) =>
                          setState(() => _confirmed = value ?? false),
                    ),
                    const Expanded(child: Text('我确认以上资料真实、完整，并同意平台进行资质审核。')),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: RuQiSpacing.md),
          const _QualificationNotice(
            message: '提交后平台将核验企业主体、法人证件与材料一致性，预计 1 个工作日内完成。',
          ),
        ],
      ),
    );
  }

  Widget _buildFooter(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(32, 12, 32, 24),
      child: Row(
        children: [
          if (_step > 0)
            OutlinedButton(
              key: const ValueKey('qualification-previous'),
              onPressed: _goPrevious,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(96, 44),
                shape: const StadiumBorder(),
              ),
              child: const Text('上一步'),
            ),
          const Spacer(),
          OutlinedButton(
            key: const ValueKey('qualification-save-draft'),
            onPressed: () => showAccountToast(context, '资质草稿已保存'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(96, 44),
              shape: const StadiumBorder(),
            ),
            child: const Text('保存草稿'),
          ),
          const SizedBox(width: RuQiSpacing.sm),
          FilledButton(
            key: const ValueKey('qualification-next'),
            onPressed: _canContinue ? _goNext : null,
            style: FilledButton.styleFrom(
              backgroundColor: context.accountPrimary,
              foregroundColor: theme.colorScheme.onPrimary,
              minimumSize: const Size(112, 44),
              shape: const StadiumBorder(),
              textStyle: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
            child: Text(_step == 2 ? '提交审核' : '下一步'),
          ),
        ],
      ),
    );
  }

  bool get _legalStepComplete {
    return _legalName.text.trim().isNotEmpty &&
        _documentNumber.text.trim().isNotEmpty &&
        (_permanent || (_startDate != null && _endDate != null)) &&
        _handheldAttached &&
        _frontAttached &&
        _backAttached;
  }

  bool get _companyStepComplete {
    return _companyName.text.trim().isNotEmpty &&
        _registrationNumber.text.trim().isNotEmpty &&
        _licenseAttached;
  }

  bool get _canContinue {
    return switch (_step) {
      0 => _legalStepComplete,
      1 => _companyStepComplete,
      _ => _confirmed && _legalStepComplete && _companyStepComplete,
    };
  }

  String get _validityLabel {
    if (_permanent) return '长期有效';
    return '${_formatDate(_startDate)} 至 ${_formatDate(_endDate)}';
  }

  void _goPrevious() {
    if (_step == 0) return;
    setState(() => _step--);
  }

  void _goNext() {
    if (!_canContinue) return;
    if (_step < 2) {
      setState(() => _step++);
      return;
    }
    widget.onSubmitted(
      BusinessQualificationDraft(
        companyName: _companyName.text.trim(),
        registrationNumber: _registrationNumber.text.trim(),
        legalRepresentative: _legalName.text.trim(),
        documentType: _documentType,
        documentNumber: _documentNumber.text.trim(),
        validity: _validityLabel,
      ),
    );
  }

  Future<void> _pickDate({required bool start}) async {
    final now = DateTime.now();
    final initial =
        (start ? _startDate : _endDate) ??
        (start ? now : now.add(const Duration(days: 365 * 5)));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1950),
      lastDate: DateTime(2100),
      helpText: start ? '选择开始日期' : '选择结束日期',
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (start) {
        _startDate = picked;
      } else {
        _endDate = picked;
      }
    });
  }

  String _formatDate(DateTime? value) {
    if (value == null) return '--';
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}

class _QualificationStepPill extends StatelessWidget {
  const _QualificationStepPill({
    required this.label,
    required this.active,
    this.onTap,
  });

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

class _DateRangeField extends StatelessWidget {
  const _DateRangeField({
    required this.start,
    required this.end,
    required this.permanent,
    required this.onStart,
    required this.onEnd,
  });

  final DateTime? start;
  final DateTime? end;
  final bool permanent;
  final VoidCallback onStart;
  final VoidCallback? onEnd;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              key: const ValueKey('qualification-start-date'),
              onTap: onStart,
              child: _dateValue(context, start, '开始日期'),
            ),
          ),
          VerticalDivider(
            width: 1,
            indent: 10,
            endIndent: 10,
            color: theme.colorScheme.outlineVariant,
          ),
          Expanded(
            child: InkWell(
              key: const ValueKey('qualification-end-date'),
              onTap: onEnd,
              child: _dateValue(context, end, permanent ? '长期有效' : '结束日期'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _dateValue(BuildContext context, DateTime? value, String hint) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      child: Row(
        children: [
          Icon(
            Icons.calendar_month_outlined,
            size: 17,
            color: accountMuted(context),
          ),
          const SizedBox(width: RuQiSpacing.sm),
          Text(
            value == null ? hint : _format(value),
            style: theme.textTheme.bodyMedium?.copyWith(
              color: value == null
                  ? accountMuted(context)
                  : theme.colorScheme.onSurface,
            ),
          ),
        ],
      ),
    );
  }

  String _format(DateTime value) {
    final month = value.month.toString().padLeft(2, '0');
    final day = value.day.toString().padLeft(2, '0');
    return '${value.year}-$month-$day';
  }
}

class _UploadRequirement extends StatelessWidget {
  const _UploadRequirement({
    required this.title,
    required this.attached,
    required this.uploadKey,
    required this.sampleIcon,
    required this.sampleLabel,
    required this.onTap,
  });

  final String title;
  final bool attached;
  final Key uploadKey;
  final IconData sampleIcon;
  final String sampleLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '* $title',
          style: theme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: RuQiSpacing.sm),
        Wrap(
          spacing: RuQiSpacing.lg,
          runSpacing: RuQiSpacing.md,
          children: [
            Material(
              color: Colors.transparent,
              child: InkWell(
                key: uploadKey,
                onTap: onTap,
                borderRadius: BorderRadius.circular(9),
                child: Container(
                  width: 112,
                  height: 100,
                  decoration: BoxDecoration(
                    color: attached
                        ? accountGreen.withValues(alpha: 0.08)
                        : accountPanelColor(context),
                    borderRadius: BorderRadius.circular(9),
                    border: Border.all(
                      color: attached
                          ? accountGreen
                          : theme.colorScheme.outlineVariant,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        attached
                            ? Icons.check_circle_outline_rounded
                            : Icons.add_rounded,
                        color: attached ? accountGreen : context.accountPrimary,
                        size: 28,
                      ),
                      const SizedBox(height: 7),
                      Text(
                        attached ? '已上传' : '上传照片',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: attached
                              ? accountGreen
                              : theme.colorScheme.onSurface,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (attached)
                        Text(
                          '点击替换',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accountMuted(context),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            SizedBox(
              width: 260,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '示例：',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: accountMuted(context),
                    ),
                  ),
                  const SizedBox(height: RuQiSpacing.xs),
                  Container(
                    width: 190,
                    height: 68,
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(7),
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          sampleIcon,
                          size: 22,
                          color: accountMuted(context),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          sampleLabel,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: accountMuted(context),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: RuQiSpacing.xs),
                  Text(
                    '图片大小 5MB 内，使用 JPG、JPEG 格式',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: accountMuted(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReviewLine extends StatelessWidget {
  const _ReviewLine({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: accountMuted(context),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _QualificationNotice extends StatelessWidget {
  const _QualificationNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: RuQiSpacing.md,
        vertical: RuQiSpacing.sm,
      ),
      decoration: BoxDecoration(
        color: context.accountPrimary.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: context.accountPrimary.withValues(alpha: 0.24),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: 17,
            color: context.accountPrimary,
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
