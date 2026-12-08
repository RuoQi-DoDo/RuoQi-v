import 'package:material_ui/material_ui.dart';

import 'theme/extension.dart';
import 'theme/tokens.dart';

const _languages = ['简体中文', 'English', '繁體中文', '日本語'];

const _timezones = ['UTC +00:00', 'UTC +08:00', 'UTC -05:00', 'UTC +09:00'];

const _weekStarts = ['星期日', '星期一', '星期六'];

const _dateStyles = <(String, String)>[
  ('YYYY(n)/M(n)/D(n)', '2018/1/7'),
  ('YYYY(n)-M(n)-D(n)', '2018-1-7'),
  ('YYYY(n).M(n).D(n)', '2018.1.7'),
  ('YYYY(n)/M(n)/D(n)D(n)', '2018/01/07'),
  ('YYYY(n)-M(n)-D(n)D(n)', '2018-01-07'),
  ('YYYY(n).M(n).D(n)D(n)', '2018.01.07'),
  ('M(n)/D(n)/YYYY(n)', '01/07/2018'),
  ('M(n).D(n).YYYY(n)', '01.07.2018'),
  ('M(n)-D(n)-YYYY(n)', '01-07-2018'),
  ('D(n)/M(n)/YYYY(n)', '07/01/2018'),
  ('D(n)-M(n)-YYYY(n)', '07-01-2018'),
  ('D(n).M(n).YYYY(n)', '07.01.2018'),
];

const _timePatterns = ['HH:mm:ss', 'HH:mm', 'HH:mm:ss.SSSS'];

const _numberSeparators = [
  '100,000.00',
  '100 000,00',
  '100000.00',
  '100.000,00',
  "100'000.00",
];

/// 本土化设置正文，供平台端与业务端控制台内嵌展示。
class LocalizationSettingsView extends StatefulWidget {
  const LocalizationSettingsView({super.key});

  @override
  State<LocalizationSettingsView> createState() =>
      _LocalizationSettingsViewState();
}

class _LocalizationSettingsViewState extends State<LocalizationSettingsView> {
  String _language = _languages.first;
  String _timezone = _timezones.first;
  String _weekStart = _weekStarts.first;
  int _dateStyleIndex = 10;
  int _timePatternIndex = 1;
  int _timeMode = 24;
  int _numberSeparatorIndex = 2;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final extension = theme.extension<RuQiThemeExtension>();
    final muted = extension?.inkMuted ?? theme.colorScheme.onSurfaceVariant;
    final panelColor = theme.brightness == Brightness.dark
        ? theme.colorScheme.surfaceContainerLow
        : theme.colorScheme.surfaceContainerLowest;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(32, 28, 32, 40),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            '本土化',
            style: zh(
              theme.textTheme.headlineMedium!.copyWith(
                color: theme.colorScheme.onSurface,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '设置账户平台的语言、时区与日期时间显示方式。',
            style: theme.textTheme.bodySmall?.copyWith(
              color: muted,
              height: 1.55,
            ),
          ),
          const SizedBox(height: RuQiSpacing.lg),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 760),
            child: Material(
              color: panelColor,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: theme.colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.all(RuQiSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _SettingField(
                      title: '默认语言',
                      description: '用户单独设置的默认语言。',
                      child: _FormControl(
                        child: DropdownButtonFormField<String>(
                          key: const ValueKey('localization-language'),
                          initialValue: _language,
                          isExpanded: true,
                          items: [
                            for (final language in _languages)
                              DropdownMenuItem(
                                value: language,
                                child: Text(language),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _language = value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.xl),
                    const Divider(),
                    const SizedBox(height: RuQiSpacing.lg),
                    Text(
                      '日期和时间',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.lg),
                    _SettingField(
                      title: '时区',
                      child: _FormControl(
                        child: DropdownButtonFormField<String>(
                          key: const ValueKey('localization-timezone'),
                          initialValue: _timezone,
                          isExpanded: true,
                          items: [
                            for (final timezone in _timezones)
                              DropdownMenuItem(
                                value: timezone,
                                child: Text(timezone),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _timezone = value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.lg),
                    _SettingField(
                      title: '一周的第一天',
                      description: '这将影响数据的展示。',
                      child: _FormControl(
                        child: DropdownButtonFormField<String>(
                          key: const ValueKey('localization-week-start'),
                          initialValue: _weekStart,
                          isExpanded: true,
                          items: [
                            for (final weekStart in _weekStarts)
                              DropdownMenuItem(
                                value: weekStart,
                                child: Text(weekStart),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _weekStart = value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.lg),
                    _SettingField(
                      title: '日期样式',
                      child: _FormControl(
                        child: DropdownButtonFormField<int>(
                          key: const ValueKey('localization-date-style'),
                          initialValue: _dateStyleIndex,
                          isExpanded: true,
                          menuMaxHeight: 420,
                          selectedItemBuilder: (_) => [
                            for (final (_, example) in _dateStyles)
                              Align(
                                alignment: Alignment.centerLeft,
                                child: Text(example),
                              ),
                          ],
                          items: [
                            for (final (index, style) in _dateStyles.indexed)
                              DropdownMenuItem(
                                value: index,
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        style.$1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.bodySmall
                                            ?.copyWith(
                                              color: muted,
                                              fontFeatures: const [
                                                FontFeature.tabularFigures(),
                                              ],
                                            ),
                                      ),
                                    ),
                                    const SizedBox(width: RuQiSpacing.md),
                                    Text(
                                      style.$2,
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                            color: theme.colorScheme.onSurface,
                                            fontFeatures: const [
                                              FontFeature.tabularFigures(),
                                            ],
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _dateStyleIndex = value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.xl),
                    _SettingField(
                      title: '时间格式',
                      child: RadioGroup<int>(
                        key: const ValueKey('localization-time-mode-group'),
                        groupValue: _timeMode,
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _timeMode = value);
                          }
                        },
                        child: Column(
                          children: [
                            RadioListTile<int>(
                              key: const ValueKey('localization-time-mode-24'),
                              value: 24,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              title: const Text('00:00:00（24小时制）'),
                            ),
                            RadioListTile<int>(
                              key: const ValueKey('localization-time-mode-12'),
                              value: 12,
                              dense: true,
                              contentPadding: EdgeInsets.zero,
                              visualDensity: VisualDensity.compact,
                              title: const Text('00:00 下午（12小时制）'),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.sm),
                    _FormControl(
                      child: DropdownButtonFormField<int>(
                        key: const ValueKey('localization-time-pattern'),
                        initialValue: _timePatternIndex,
                        isExpanded: true,
                        items: [
                          for (final (index, pattern) in _timePatterns.indexed)
                            DropdownMenuItem(
                              value: index,
                              child: Text(
                                pattern,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _timePatternIndex = value);
                          }
                        },
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.xl),
                    const Divider(),
                    const SizedBox(height: RuQiSpacing.lg),
                    _SettingField(
                      title: '数字分隔器',
                      child: _FormControl(
                        child: DropdownButtonFormField<int>(
                          key: const ValueKey('localization-number-separator'),
                          initialValue: _numberSeparatorIndex,
                          isExpanded: true,
                          items: [
                            for (final (index, sample)
                                in _numberSeparators.indexed)
                              DropdownMenuItem(
                                value: index,
                                child: Text(
                                  sample,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                          onChanged: (value) {
                            if (value != null) {
                              setState(() => _numberSeparatorIndex = value);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.xl),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                '本土化设置已保存：${_dateStyles[_dateStyleIndex].$2}',
                              ),
                            ),
                          );
                        },
                        child: const Text('保存设置'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SettingField extends StatelessWidget {
  const _SettingField({
    required this.title,
    required this.child,
    this.description,
  });

  final String title;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final muted =
        theme.extension<RuQiThemeExtension>()?.inkMuted ??
        theme.colorScheme.onSurfaceVariant;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: theme.textTheme.titleSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
        ),
        if (description != null) ...[
          const SizedBox(height: 6),
          Text(
            description!,
            style: theme.textTheme.bodySmall?.copyWith(
              color: muted,
              height: 1.5,
            ),
          ),
        ],
        const SizedBox(height: 10),
        child,
      ],
    );
  }
}

class _FormControl extends StatelessWidget {
  const _FormControl({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: child,
    );
  }
}
