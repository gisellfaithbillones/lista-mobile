import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme/app_theme.dart';

class SearchBarWidget extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final String placeholder;
  final VoidCallback? onSubmit;
  final VoidCallback? onFilterPress;
  final bool showFilter;

  const SearchBarWidget({
    super.key,
    required this.value,
    required this.onChanged,
    this.placeholder = 'Search businesses...',
    this.onSubmit,
    this.onFilterPress,
    this.showFilter = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).brightness == Brightness.dark
        ? AppColors.dark
        : AppColors.light;
    return Row(
      children: [
        Expanded(
          child: Container(
            height: Spacing.inputHeight,
            decoration: BoxDecoration(
              color: colors.backgroundDefault,
              borderRadius: BorderRadius.circular(BorderRadiusValues.md),
              boxShadow: AppShadows.card,
            ),
            child: TextField(
              controller: TextEditingController(text: value)..selection = TextSelection.collapsed(offset: value.length),
              onChanged: onChanged,
              onSubmitted: (_) => onSubmit?.call(),
              decoration: InputDecoration(
                hintText: placeholder,
                hintStyle:
                    TextStyle(color: colors.textSecondary, fontSize: 16),
                prefixIcon:
                    Icon(Icons.search, color: colors.textSecondary, size: 20),
                suffixIcon: value.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.cancel,
                            color: colors.textSecondary, size: 18),
                        onPressed: () => onChanged(''),
                      )
                    : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(horizontal: Spacing.lg, vertical: 12),
              ),
              style: TextStyle(color: colors.text, fontSize: 16),
            ),
          ),
        ),
        if (showFilter && onFilterPress != null) ...[
          const SizedBox(width: Spacing.md),
          Material(
            color: colors.primary,
            borderRadius: BorderRadius.circular(BorderRadiusValues.md),
            child: InkWell(
              onTap: onFilterPress,
              borderRadius: BorderRadius.circular(BorderRadiusValues.md),
              child: SizedBox(
                width: Spacing.inputHeight,
                height: Spacing.inputHeight,
                child: Icon(Icons.tune, color: Colors.white, size: 20),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
