import 'package:flutter/rendering.dart' show SelectedContent;
import 'package:material_ui/material_ui.dart';

/// 全站文案可选中复制：`MaterialApp.builder` 用的包裹函数。
///
/// ```dart
/// MaterialApp(builder: ruoQiSelectionBuilder, ...)
/// ```
///
/// 放在 `builder` 里而不是各个页面里，一次性覆盖所有路由与弹窗：
/// 版本号、端口、ID、说明文案都能直接拖选 / 长按取词。
///
/// `SelectionArea` 只接管「拖拽选择」手势，点击（入口卡片、按钮）、
/// 滚动、输入框编辑都不受影响；测试见 `widget_test` 的入口卡片点击用例。
Widget ruoQiSelectionBuilder(BuildContext context, Widget? child) {
  if (child == null) {
    return const SizedBox.shrink();
  }
  // SelectableRegion 需要「祖先里有 Overlay」来承载选区手柄与工具条，
  // 而 MaterialApp.builder 位于 Navigator（自带 Overlay）之上、又被
  // LookupBoundary 包住，看不到 Navigator 的 Overlay，所以这里自带一层
  // 只放一个条目的 Overlay；整棵页面树都在同一条条目里，
  // 因此路由、弹窗、下拉等仍共用一个选区。
  return Overlay(
    initialEntries: [
      OverlayEntry(
        builder: (_) =>
            Positioned.fill(child: _RuoQiSelectionArea(child: child)),
      ),
    ],
  );
}

/// 全站选择区默认不参与焦点竞争。
///
/// `SelectionArea` 会在每次鼠标按下时立即请求主焦点，即使点在空白处。
/// 主焦点变化会让所有 `Focus` / `FocusScope` 依赖重建，在 Web 上表现为
/// 整页闪一下。这里只在真正产生文本选区时临时允许选择区获取焦点；
/// 选区清空后回到默认状态，因此普通点击不会打断当前输入框，也不会刷新
/// 整棵焦点树。
class _RuoQiSelectionArea extends StatefulWidget {
  const _RuoQiSelectionArea({required this.child});

  final Widget child;

  @override
  State<_RuoQiSelectionArea> createState() => _RuoQiSelectionAreaState();
}

class _RuoQiSelectionAreaState extends State<_RuoQiSelectionArea> {
  late final FocusNode _focusNode;
  bool _hasSelection = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode(
      debugLabel: 'RuoQiSelectionArea',
      canRequestFocus: false,
    )..addListener(_handleFocusChanged);
  }

  @override
  void dispose() {
    _focusNode
      ..removeListener(_handleFocusChanged)
      ..dispose();
    super.dispose();
  }

  void _handleFocusChanged() {
    if (!_focusNode.hasFocus && !_hasSelection) {
      _focusNode.canRequestFocus = false;
    }
  }

  void _handleSelectionChanged(SelectedContent? content) {
    final next = content != null && content.plainText.isNotEmpty;
    _hasSelection = next;
    if (next) {
      _focusNode.canRequestFocus = true;
      _focusNode.requestFocus();
    } else if (!_focusNode.hasFocus) {
      _focusNode.canRequestFocus = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return SelectionArea(
      focusNode: _focusNode,
      onSelectionChanged: _handleSelectionChanged,
      child: widget.child,
    );
  }
}
