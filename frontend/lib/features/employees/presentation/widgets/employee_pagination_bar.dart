import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/zylu_logo_loader.dart';

/// Responsive pagination controls supporting page navigation and page-size selection.
class EmployeePaginationBar extends StatelessWidget {
  const EmployeePaginationBar({
    super.key,
    required this.currentPage,
    required this.lastPage,
    required this.perPage,
    required this.totalItems,
    required this.visibleCount,
    required this.onPageChanged,
    required this.onPerPageChanged,
  });

  final int currentPage;
  final int lastPage;
  final int perPage;
  final int totalItems;
  final int visibleCount;
  final ValueChanged<int> onPageChanged;
  final ValueChanged<int> onPerPageChanged;

  @override
  Widget build(BuildContext context) {
    if (totalItems <= 0) {
      return const SizedBox.shrink();
    }

    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    final startItem = ((currentPage - 1) * perPage) + 1;
    final endItem = (startItem + visibleCount - 1).clamp(startItem, totalItems);
    final summaryText = 'Showing $startItem–$endItem of $totalItems';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: themeExt.neutralCardSurface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: themeExt.neutralCardBorder),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < 620;
          final pageTokens = _buildPageTokens(currentPage, lastPage);

          final rangeInfo = Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                summaryText,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: themeExt.textSecondary,
                ),
              ),
              PageSizeSelector(
                perPage: perPage,
                onChanged: onPerPageChanged,
              ),
            ],
          );

          final controls = Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PaginationNavButton(
                icon: LucideIcons.chevronLeft,
                tooltip: 'Previous page',
                enabled: currentPage > 1,
                onTap: () => onPageChanged(currentPage - 1),
              ),
              for (final token in pageTokens)
                if (token == null)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Text(
                      '…',
                      style: TextStyle(
                        color: themeExt.textMuted,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  )
                else
                  PaginationPageChip(
                    page: token,
                    selected: token == currentPage,
                    onTap: () => onPageChanged(token),
                  ),
              PaginationNavButton(
                icon: LucideIcons.chevronRight,
                tooltip: 'Next page',
                enabled: currentPage < lastPage,
                onTap: () => onPageChanged(currentPage + 1),
              ),
            ],
          );

          if (isCompact) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                rangeInfo,
                if (lastPage > 1) ...[
                  const SizedBox(height: 10),
                  controls,
                ],
              ],
            );
          }

          return Row(
            children: [
              Expanded(child: rangeInfo),
              if (lastPage > 1) controls,
            ],
          );
        },
      ),
    );
  }

  /// Generates compact page list with null placeholders for ellipsis.
  static List<int?> _buildPageTokens(int current, int last) {
    if (last <= 5) {
      return [for (int i = 1; i <= last; i++) i];
    }

    final pages = <int>{1, last, current - 1, current, current + 1}
        .where((p) => p >= 1 && p <= last)
        .toList()
      ..sort();

    final tokens = <int?>[];
    for (int i = 0; i < pages.length; i++) {
      if (i > 0 && pages[i] - pages[i - 1] > 1) {
        tokens.add(null);
      }
      tokens.add(pages[i]);
    }
    return tokens;
  }
}

class PageSizeSelector extends StatelessWidget {
  const PageSizeSelector({
    super.key,
    required this.perPage,
    required this.onChanged,
  });

  final int perPage;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;
    const options = [12, 24, 48];
    final current = options.contains(perPage) ? perPage : 12;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: themeExt.pillBg,
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: themeExt.neutralCardBorder),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<int>(
          value: current,
          isDense: true,
          dropdownColor: themeExt.elevatedSurface,
          icon: Icon(
            LucideIcons.chevronDown,
            size: 14,
            color: themeExt.textSecondary,
          ),
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: themeExt.textPrimary,
          ),
          items: [
            for (final size in options)
              DropdownMenuItem<int>(
                value: size,
                child: Text('$size / page'),
              ),
          ],
          onChanged: (value) {
            if (value != null) {
              onChanged(value);
            }
          },
        ),
      ),
    );
  }
}

class PaginationNavButton extends StatelessWidget {
  const PaginationNavButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.enabled,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Tooltip(
      message: tooltip,
      child: Material(
        color: themeExt.pillBg,
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          onTap: enabled ? onTap : null,
          borderRadius: BorderRadius.circular(9),
          child: Container(
            width: 34,
            height: 34,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(color: themeExt.neutralCardBorder),
            ),
            child: Icon(
              icon,
              size: 16,
              color: enabled
                  ? themeExt.textPrimary
                  : themeExt.textMuted.withValues(alpha: 0.45),
            ),
          ),
        ),
      ),
    );
  }
}

class PaginationPageChip extends StatelessWidget {
  const PaginationPageChip({
    super.key,
    required this.page,
    required this.selected,
    required this.onTap,
  });

  final int page;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    return Material(
      color: selected ? themeExt.crimsonAccent : themeExt.pillBg,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
          padding: const EdgeInsets.symmetric(horizontal: 10),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: selected
                  ? themeExt.crimsonAccent
                  : themeExt.neutralCardBorder,
            ),
          ),
          child: Text(
            '$page',
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w700,
              color: selected ? Colors.white : themeExt.textSecondary,
            ),
          ),
        ),
      ),
    );
  }
}

/// Scroll-based infinite pagination footer rendered on mobile viewports.
class ScrollPaginationFooter extends StatelessWidget {
  const ScrollPaginationFooter({
    super.key,
    required this.isLoadingMore,
    required this.hasMore,
    required this.loadedCount,
    required this.totalCount,
    required this.onLoadMore,
  });

  final bool isLoadingMore;
  final bool hasMore;
  final int loadedCount;
  final int totalCount;
  final VoidCallback onLoadMore;

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<EmployeeHighlightTheme>()!;

    final Widget child;
    if (isLoadingMore) {
      child = const Center(
        key: ValueKey('scroll-loading-more'),
        child: ZyluLogoLoader(
          size: 46,
          message: 'Loading more employees...',
        ),
      );
    } else if (hasMore) {
      child = Center(
        key: const ValueKey('scroll-load-more-button'),
        child: OutlinedButton.icon(
          onPressed: onLoadMore,
          style: OutlinedButton.styleFrom(
            foregroundColor: themeExt.textSecondary,
            side: BorderSide(color: themeExt.neutralCardBorder),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          icon: const Icon(LucideIcons.chevronDown, size: 15),
          label: Text(
            'Load more ($loadedCount of $totalCount)',
            style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
          ),
        ),
      );
    } else {
      child = Center(
        key: const ValueKey('scroll-all-loaded'),
        child: Text(
          'Showing all $totalCount employees',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: themeExt.textMuted,
          ),
        ),
      );
    }

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 86),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: child,
        ),
      ),
    );
  }
}
