import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import 'theme/extension.dart';
import 'theme/tokens.dart';

/// 页面业务数据来源。
enum RuoQiDataSourceMode {
  mock('原型'),
  apiDevelopment('开发环境'),
  apiTest('测试环境'),
  apiProduction('生产环境');

  const RuoQiDataSourceMode(this.label);

  final String label;

  bool get isMock => this == RuoQiDataSourceMode.mock;
  bool get isApi => this != RuoQiDataSourceMode.mock;
}

/// 当前所有数据域组合后的展示状态。
enum RuoQiDataSourceStatus {
  mock('原型'),
  api('API'),
  mixed('混合');

  const RuoQiDataSourceStatus(this.label);

  final String label;
}

/// 一个可单独指定数据来源的业务域。
@immutable
class RuoQiDataSourceDomain {
  const RuoQiDataSourceDomain({
    required this.id,
    required this.label,
    this.mockAvailable = true,
    this.apiAvailable = false,
  });

  final String id;
  final String label;

  /// 该域是否提供原型数据实现。
  final bool mockAvailable;

  /// 该域是否已经完成真实 API 接入。
  ///
  /// 未接入时，强制选择任一 API 环境会展示明确的待接入页，
  /// 不会悄悄回退到原型数据。
  final bool apiAvailable;

  @override
  bool operator ==(Object other) {
    return other is RuoQiDataSourceDomain &&
        other.id == id &&
        other.label == label &&
        other.mockAvailable == mockAvailable &&
        other.apiAvailable == apiAvailable;
  }

  @override
  int get hashCode => Object.hash(id, label, mockAvailable, apiAvailable);
}

/// 全局数据源及分域覆盖配置。
@immutable
class RuoQiDataSourceSelection {
  const RuoQiDataSourceSelection({
    this.defaultMode = RuoQiDataSourceMode.mock,
    this.overrides = const {},
  });

  final RuoQiDataSourceMode defaultMode;
  final Map<String, RuoQiDataSourceMode> overrides;

  RuoQiDataSourceMode modeFor(String domainId) {
    return overrides[domainId] ?? defaultMode;
  }

  RuoQiDataSourceStatus statusFor(Iterable<RuoQiDataSourceDomain> domains) {
    var hasMock = false;
    var hasApi = false;
    for (final domain in domains) {
      if (modeFor(domain.id).isApi) {
        hasApi = true;
      } else {
        hasMock = true;
      }
    }
    if (hasMock && hasApi) return RuoQiDataSourceStatus.mixed;
    if (hasApi) return RuoQiDataSourceStatus.api;
    return RuoQiDataSourceStatus.mock;
  }

  RuoQiDataSourceSelection copyWith({
    RuoQiDataSourceMode? defaultMode,
    Map<String, RuoQiDataSourceMode>? overrides,
  }) {
    return RuoQiDataSourceSelection(
      defaultMode: defaultMode ?? this.defaultMode,
      overrides: overrides ?? this.overrides,
    );
  }

  String get signature {
    final entries = overrides.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    final overrideText = entries
        .map((entry) => '${entry.key}=${entry.value.name}')
        .join(',');
    return '${defaultMode.name}($overrideText)';
  }

  /// 从 `--dart-define` 读取初始配置。
  ///
  /// `DATA_SOURCE` 支持 `mock` / `dev` / `test` / `production`；
  /// `API_ENVIRONMENT` 可在 `DATA_SOURCE=api` 时指定
  /// `local` / `test` / `production`；
  /// `DATA_SOURCE_OVERRIDES` 的格式示例：`system=mock,wms=test`。
  static RuoQiDataSourceSelection fromEnvironment({
    required Iterable<RuoQiDataSourceDomain> domains,
  }) {
    const defaultRaw = String.fromEnvironment('DATA_SOURCE');
    const apiEnvironmentRaw = String.fromEnvironment(
      'API_ENVIRONMENT',
      defaultValue: 'test',
    );
    const overridesRaw = String.fromEnvironment('DATA_SOURCE_OVERRIDES');
    final requestedMode = defaultRaw.isEmpty
        ? (kReleaseMode
              ? RuoQiDataSourceMode.apiProduction
              : RuoQiDataSourceMode.mock)
        : parseMode(defaultRaw) ?? RuoQiDataSourceMode.mock;
    final requestedEnvironment = parseMode(apiEnvironmentRaw);
    final defaultMode =
        requestedMode.isApi && requestedEnvironment?.isApi == true
        ? requestedEnvironment!
        : requestedMode;
    final knownDomains = {for (final domain in domains) domain.id};
    final overrides = <String, RuoQiDataSourceMode>{};

    for (final item in overridesRaw.split(',')) {
      final parts = item.trim().split('=');
      if (parts.length != 2) continue;
      final domainId = parts[0].trim();
      final mode = parseMode(parts[1]);
      if (mode == null || !knownDomains.contains(domainId)) continue;
      overrides[domainId] = mode;
    }

    return RuoQiDataSourceSelection(
      defaultMode: defaultMode,
      overrides: Map.unmodifiable(overrides),
    );
  }

  static RuoQiDataSourceMode? parseMode(String value) {
    return switch (value.trim().toLowerCase()) {
      'mock' || 'prototype' => RuoQiDataSourceMode.mock,
      'dev' ||
      'local' ||
      'development' ||
      'api-dev' => RuoQiDataSourceMode.apiDevelopment,
      'api' || 'real' || 'test' || 'api-test' => RuoQiDataSourceMode.apiTest,
      'prod' || 'production' || 'api-prod' => RuoQiDataSourceMode.apiProduction,
      _ => null,
    };
  }

  @override
  bool operator ==(Object other) {
    if (other is! RuoQiDataSourceSelection ||
        other.defaultMode != defaultMode ||
        other.overrides.length != overrides.length) {
      return false;
    }
    for (final entry in overrides.entries) {
      if (other.overrides[entry.key] != entry.value) return false;
    }
    return true;
  }

  @override
  int get hashCode {
    final entries = overrides.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return Object.hash(
      defaultMode,
      Object.hashAll(
        entries.map((entry) => Object.hash(entry.key, entry.value)),
      ),
    );
  }
}

abstract final class RuoQiDataSourceEnvironment {
  /// 数据源切换入口只在 Debug 开发构建中显示。
  static bool get switchEnabled => kDebugMode;

  /// 本地开发后端地址。
  ///
  /// 默认与 `backend/etc/config_dev.toml` 的 `web.port = 9009` 保持一致。
  static const developmentApiBaseUrl = String.fromEnvironment(
    'RUIQI_DEV_API_BASE_URL',
    defaultValue: 'http://127.0.0.1:9009',
  );
}

/// 向整个应用提供当前数据源配置。
///
/// 放在 `MaterialApp` 外层，首页顶栏、控制台顶栏和弹窗都能读取并使用同一份配置。
class RuoQiDataSourceScope extends InheritedWidget {
  const RuoQiDataSourceScope({
    super.key,
    required this.selection,
    required this.domains,
    required this.showSwitcher,
    required super.child,
    this.onChanged,
    this.onResetMock,
  });

  final RuoQiDataSourceSelection selection;
  final List<RuoQiDataSourceDomain> domains;
  final bool showSwitcher;
  final ValueChanged<RuoQiDataSourceSelection>? onChanged;
  final VoidCallback? onResetMock;

  static RuoQiDataSourceScope? maybeOf(BuildContext context) {
    return context.dependOnInheritedWidgetOfExactType<RuoQiDataSourceScope>();
  }

  @override
  bool updateShouldNotify(covariant RuoQiDataSourceScope oldWidget) {
    return selection != oldWidget.selection ||
        showSwitcher != oldWidget.showSwitcher ||
        !listEquals(domains, oldWidget.domains);
  }
}

/// 数据域的真实 API 门控。
///
/// 原型模式直接显示页面；API 模式只有该域已经完成真实接入时才显示页面。
/// 未完成接入时展示明确提示，避免误把原型数据当成真实数据。
class RuoQiDataSourceGate extends StatelessWidget {
  const RuoQiDataSourceGate({
    super.key,
    required this.domainId,
    required this.child,
    this.showDevSwitcher = false,
  });

  final String domainId;
  final Widget child;

  /// 页面没有自有顶栏时，在待接入页右上角补一个开发切换入口。
  final bool showDevSwitcher;

  @override
  Widget build(BuildContext context) {
    final scope = RuoQiDataSourceScope.maybeOf(context);
    if (scope == null) return child;

    RuoQiDataSourceDomain? domain;
    for (final item in scope.domains) {
      if (item.id == domainId) {
        domain = item;
        break;
      }
    }
    final mode = scope.selection.modeFor(domainId);
    final available = mode.isMock
        ? domain?.mockAvailable ?? true
        : domain?.apiAvailable ?? false;
    if (available) return child;

    final pendingKind = mode.isApi ? 'api' : 'mock';
    return _DataSourcePendingNotice(
      key: ValueKey('data-source-$pendingKind-pending-$domainId'),
      domainLabel: domain?.label ?? domainId,
      mode: mode,
      canSwitchBack: scope.showSwitcher && scope.onChanged != null,
      showDevSwitcher: showDevSwitcher,
    );
  }
}

/// 顶栏开发数据源按钮。
///
/// 仅在开发构建（或显式打开切换开关的演示构建）中显示。
class RuoQiDataSourceDevButton extends StatelessWidget {
  const RuoQiDataSourceDevButton({super.key, this.compact = false});

  static const double compactWidth = 56;

  /// 手机端顶栏/胶囊左侧使用更紧凑的无箭头样式。
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final scope = RuoQiDataSourceScope.maybeOf(context);
    if (scope == null ||
        !scope.showSwitcher ||
        (scope.onChanged == null && scope.onResetMock == null)) {
      return const SizedBox.shrink();
    }

    final status = scope.selection.statusFor(scope.domains);
    final (label, foreground, background, border) = _toneFor(
      context,
      status,
      scope.selection.defaultMode,
    );
    final tooltip = switch (status) {
      RuoQiDataSourceStatus.mock => '数据源：原型。点击切换',
      RuoQiDataSourceStatus.api =>
        '数据源：${scope.selection.defaultMode.label}。点击切换',
      RuoQiDataSourceStatus.mixed => '数据源：混合。点击切换',
    };

    return Tooltip(
      message: tooltip,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          key: const ValueKey('data-source-dev-button'),
          onTap: () => showRuoQiDataSourcePanel(context),
          borderRadius: BorderRadius.circular(15),
          child: Container(
            width: compact ? compactWidth : null,
            height: compact ? 26 : 30,
            padding: EdgeInsets.symmetric(horizontal: compact ? 6 : 10),
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(compact ? 13 : 15),
              border: Border.all(color: border),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: foreground,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: foreground,
                    fontWeight: FontWeight.w700,
                    fontSize: compact ? 11 : null,
                  ),
                ),
                if (!compact) ...[
                  const SizedBox(width: 2),
                  Icon(Icons.expand_more_rounded, size: 16, color: foreground),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

(String, Color, Color, Color) _toneFor(
  BuildContext context,
  RuoQiDataSourceStatus status,
  RuoQiDataSourceMode defaultMode,
) {
  final colorScheme = Theme.of(context).colorScheme;
  final extension = Theme.of(context).extension<RuQiThemeExtension>();
  final semanticColor = status == RuoQiDataSourceStatus.api
      ? colorScheme.primary
      : extension?.warning ?? const Color(0xFF9A6700);
  return (
    switch (status) {
      RuoQiDataSourceStatus.mock => '原型',
      RuoQiDataSourceStatus.api => switch (defaultMode) {
        RuoQiDataSourceMode.apiDevelopment => '开发',
        RuoQiDataSourceMode.apiProduction => '生产',
        RuoQiDataSourceMode.apiTest => '测试',
        RuoQiDataSourceMode.mock => '原型',
      },
      RuoQiDataSourceStatus.mixed => '混合',
    },
    semanticColor,
    semanticColor.withValues(alpha: 0.12),
    semanticColor.withValues(alpha: 0.36),
  );
}

/// 打开开发数据源面板。
///
/// 页面可以把它挂在自己的“设置”或“我的”入口上，不一定放在顶栏。
Future<void> showRuoQiDataSourcePanel(BuildContext context) async {
  final scope = RuoQiDataSourceScope.maybeOf(context);
  if (scope == null ||
      !scope.showSwitcher ||
      (scope.onChanged == null && scope.onResetMock == null)) {
    return;
  }
  final result = await showDialog<_DataSourceDialogResult>(
    context: context,
    builder: (_) => _DataSourceDialog(selection: scope.selection),
  );
  if (result == null || !context.mounted) return;
  if (result.resetMock) {
    scope.onResetMock?.call();
    return;
  }
  final selection = result.selection;
  if (selection != null && selection != scope.selection) {
    scope.onChanged?.call(selection);
  }
}

class _DataSourceDialogResult {
  const _DataSourceDialogResult.apply(this.selection) : resetMock = false;

  const _DataSourceDialogResult.reset() : selection = null, resetMock = true;

  final RuoQiDataSourceSelection? selection;
  final bool resetMock;
}

class _DataSourceDialog extends StatefulWidget {
  const _DataSourceDialog({required this.selection});

  final RuoQiDataSourceSelection selection;

  @override
  State<_DataSourceDialog> createState() => _DataSourceDialogState();
}

class _DataSourceDialogState extends State<_DataSourceDialog> {
  late RuoQiDataSourceMode _defaultMode;
  late Map<String, RuoQiDataSourceMode> _overrides;

  @override
  void initState() {
    super.initState();
    _defaultMode = widget.selection.defaultMode;
    _overrides = Map.of(widget.selection.overrides);
  }

  RuoQiDataSourceSelection get _draft {
    return RuoQiDataSourceSelection(
      defaultMode: _defaultMode,
      overrides: Map.unmodifiable(_overrides),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final draft = _draft;
    return Dialog(
      insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560),
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(RuQiSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.dns_outlined, color: colorScheme.primary),
                    const SizedBox(width: RuQiSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('数据源', style: theme.textTheme.titleLarge),
                          const SizedBox(height: 2),
                          Text(
                            '选择本次运行使用的数据模式',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: '关闭',
                      onPressed: () => Navigator.of(context).pop(),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
                const SizedBox(height: RuQiSpacing.lg),
                SegmentedButton<RuoQiDataSourceMode>(
                  key: const ValueKey('data-source-global-mode'),
                  segments: const [
                    ButtonSegment(
                      value: RuoQiDataSourceMode.mock,
                      label: Text(
                        '原型数据',
                        key: ValueKey('data-source-global-mock'),
                      ),
                      icon: Icon(Icons.science_outlined),
                    ),
                    ButtonSegment(
                      value: RuoQiDataSourceMode.apiDevelopment,
                      label: Text(
                        '开发环境',
                        key: ValueKey('data-source-global-development'),
                      ),
                      icon: Icon(Icons.computer_outlined),
                    ),
                    ButtonSegment(
                      value: RuoQiDataSourceMode.apiTest,
                      label: Text(
                        '测试环境',
                        key: ValueKey('data-source-global-api'),
                      ),
                      icon: Icon(Icons.science_outlined),
                    ),
                    ButtonSegment(
                      value: RuoQiDataSourceMode.apiProduction,
                      label: Text(
                        '生产环境',
                        key: ValueKey('data-source-global-production'),
                      ),
                      icon: Icon(Icons.cloud_done_outlined),
                    ),
                  ],
                  selected: {_defaultMode},
                  onSelectionChanged: (selected) {
                    setState(() => _defaultMode = selected.first);
                  },
                ),
                const SizedBox(height: RuQiSpacing.lg),
                Container(
                  padding: const EdgeInsets.all(RuQiSpacing.sm),
                  decoration: BoxDecoration(
                    color: colorScheme.surfaceContainerLow,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: colorScheme.outlineVariant),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        size: 18,
                        color: colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: RuQiSpacing.sm),
                      Expanded(
                        child: Text(
                          _defaultMode.isMock
                              ? '优先使用原型数据；未提供原型的模块会继续使用测试环境。'
                              : switch (_defaultMode) {
                                  RuoQiDataSourceMode.apiDevelopment =>
                                    '连接本地开发后端（${RuoQiDataSourceEnvironment.developmentApiBaseUrl}）；未接入 API 的模块会显示待接入提示。',
                                  RuoQiDataSourceMode.apiProduction =>
                                    '连接正式后端，请确认当前账号和操作对象属于生产环境。',
                                  _ => '连接测试后端；未接入测试环境的模块会显示待接入提示。',
                                },
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: RuQiSpacing.lg),
                LayoutBuilder(
                  builder: (context, constraints) {
                    final reset = OutlinedButton.icon(
                      key: const ValueKey('data-source-reset'),
                      onPressed: () =>
                          Navigator.of(context)
                              .pop(const _DataSourceDialogResult.reset()),
                      icon: const Icon(Icons.restart_alt_rounded, size: 18),
                      label: const Text('重置原型数据'),
                    );
                    final cancel = TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('取消'),
                    );
                    final apply = FilledButton(
                      key: const ValueKey('data-source-apply'),
                      onPressed: draft == widget.selection
                          ? null
                          : () =>
                                Navigator.of(context)
                                    .pop(_DataSourceDialogResult.apply(draft)),
                      child: const Text('应用'),
                    );
                    if (constraints.maxWidth >= 420) {
                      return Row(
                        children: [
                          reset,
                          const Spacer(),
                          cancel,
                          const SizedBox(width: RuQiSpacing.sm),
                          apply,
                        ],
                      );
                    }
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        apply,
                        const SizedBox(height: RuQiSpacing.sm),
                        Row(
                          children: [
                            Expanded(child: reset),
                            const SizedBox(width: RuQiSpacing.sm),
                            cancel,
                          ],
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DataSourcePendingNotice extends StatelessWidget {
  const _DataSourcePendingNotice({
    super.key,
    required this.domainLabel,
    required this.mode,
    required this.canSwitchBack,
    required this.showDevSwitcher,
  });

  final String domainLabel;
  final RuoQiDataSourceMode mode;
  final bool canSwitchBack;
  final bool showDevSwitcher;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isApi = mode.isApi;
    final title = isApi ? '$domainLabel的真实 API 尚未接入' : '$domainLabel的原型数据尚未接入';
    final description = switch ((isApi, canSwitchBack)) {
      (true, true) => '当前选择了真实 API 模式。完成接口接入后，此域会自动使用真实数据；开发时也可以从右上角切回原型数据。',
      (true, false) => '当前选择了真实 API 模式，请完成该业务域的接口接入。',
      (false, true) => '当前选择了原型模式，但该业务域目前只提供真实 API。开发时可以从右上角切回真实 API。',
      (false, false) => '当前选择了原型模式，但该业务域目前只提供真实 API。',
    };
    return Stack(
      fit: StackFit.expand,
      children: [
        ColoredBox(
          color: colorScheme.surface,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.all(RuQiSpacing.xl),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: colorScheme.surfaceContainerHigh,
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        isApi
                            ? Icons.cloud_off_outlined
                            : Icons.science_outlined,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: RuQiSpacing.lg),
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: RuQiSpacing.sm),
                    Text(
                      description,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (showDevSwitcher && canSwitchBack)
          const Positioned(
            top: 12,
            right: 12,
            child: SafeArea(child: RuoQiDataSourceDevButton(compact: true)),
          ),
      ],
    );
  }
}
