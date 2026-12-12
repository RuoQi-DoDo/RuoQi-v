import 'package:material_ui/material_ui.dart';
import 'package:common/common.dart';

/// 可搜索的上级菜单选择器。
class MenuSearchableDropdown extends StatefulWidget {
  const MenuSearchableDropdown({
    super.key,
    required this.value,
    required this.options,
    required this.onChanged,
    this.label = '* 上级菜单',
    this.menuWidth = 420,
  });

  final String value;
  final List<String> options;
  final ValueChanged<String> onChanged;
  final String label;
  final double menuWidth;

  @override
  State<MenuSearchableDropdown> createState() => _MenuSearchableDropdownState();
}

class _MenuSearchableDropdownState extends State<MenuSearchableDropdown> {
  final MenuController _controller = MenuController();
  String _query = '';

  List<String> get _filtered {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return widget.options;
    return [
      for (final option in widget.options)
        if (option.toLowerCase().contains(query)) option,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MenuAnchor(
      controller: _controller,
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(theme.colorScheme.surface),
        surfaceTintColor: const WidgetStatePropertyAll(Colors.transparent),
        elevation: const WidgetStatePropertyAll(8),
        padding: const WidgetStatePropertyAll(EdgeInsets.all(RuQiSpacing.sm)),
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
            side: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
      ),
      menuChildren: [
        SizedBox(
          width: widget.menuWidth,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              RuQiSearchField(
                key: const ValueKey('menu-parent-search'),
                hintText: '搜索上级菜单',
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
              ),
              const SizedBox(height: RuQiSpacing.xs),
              if (_filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(RuQiSpacing.md),
                  child: Text('无匹配菜单'),
                )
              else
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final (index, option) in _filtered.take(8).indexed)
                      MenuItemButton(
                        key: ValueKey('menu-parent-option-$index'),
                        onPressed: () {
                          widget.onChanged(option);
                          _controller.close();
                          setState(() => _query = '');
                        },
                        leadingIcon: SizedBox(
                          width: 18,
                          child: option == widget.value
                              ? Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: theme.colorScheme.primary,
                                )
                              : null,
                        ),
                        style: ButtonStyle(
                          minimumSize: const WidgetStatePropertyAll(
                            Size(320, 40),
                          ),
                          padding: const WidgetStatePropertyAll(
                            EdgeInsets.symmetric(horizontal: RuQiSpacing.sm),
                          ),
                          backgroundColor: WidgetStatePropertyAll(
                            option == widget.value
                                ? theme.colorScheme.primaryContainer
                                : Colors.transparent,
                          ),
                          foregroundColor: WidgetStatePropertyAll(
                            option == widget.value
                                ? theme.colorScheme.primary
                                : theme.colorScheme.onSurface,
                          ),
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(6),
                            ),
                          ),
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(option),
                        ),
                      ),
                  ],
                ),
            ],
          ),
        ),
      ],
      builder: (context, controller, child) => InkWell(
        key: const ValueKey('menu-parent-selector'),
        borderRadius: BorderRadius.circular(6),
        onTap: controller.isOpen ? controller.close : controller.open,
        child: InputDecorator(
          isEmpty: false,
          decoration: InputDecoration(
            labelText: widget.label,
            suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
          ),
          child: Text(
            widget.value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}
