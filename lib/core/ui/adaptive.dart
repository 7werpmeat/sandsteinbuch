import 'dart:ui' show ImageFilter;

import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// iPhone, iPad and Mac follow Apple's design language; everything else Material 3.
/// Read per call: the static AppTheme would freeze the platform it was built on.
bool get isApplePlatform =>
    defaultTargetPlatform == TargetPlatform.iOS ||
    defaultTargetPlatform == TargetPlatform.macOS;

/// Page with a title: iOS large title that shrinks on scroll, or a Material app bar.
class AppPageScaffold extends StatelessWidget {
  const AppPageScaffold({
    required this.title,
    required this.children,
    this.padding = const EdgeInsets.all(16),
    this.actions = const [],
    super.key,
  });

  final String title;
  final List<Widget> children;
  final EdgeInsets padding;

  /// Buttons at the trailing edge of the title bar (e.g. "+").
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    if (!isApplePlatform) {
      return Scaffold(
        appBar: AppBar(title: Text(title), actions: actions),
        body: SafeArea(
          child: ListView(padding: padding, children: children),
        ),
      );
    }

    final background = Theme.of(context).scaffoldBackgroundColor;
    // Scaffold stays as Material ancestor for cards, chips and buttons.
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          CupertinoSliverNavigationBar(
            largeTitle: Text(title),
            // Own back button: the default one draws a CupertinoIcons glyph
            // that renders as "?" without the cupertino_icons font.
            automaticallyImplyLeading: false,
            leading: Navigator.of(context).canPop()
                ? CupertinoButton(
                    padding: EdgeInsets.zero,
                    minimumSize: const Size.square(44),
                    onPressed: () => Navigator.of(context).maybePop(),
                    child: Icon(
                      Icons.arrow_back_ios_new,
                      semanticLabel: MaterialLocalizations.of(context)
                          .backButtonTooltip,
                    ),
                  )
                : null,
            trailing: actions.isEmpty
                ? null
                : Row(mainAxisSize: MainAxisSize.min, children: actions),
            backgroundColor: background.withValues(alpha: 0.85),
            border: null,
          ),
          SliverSafeArea(
            top: false,
            sliver: SliverPadding(
              padding: padding,
              sliver: SliverList.list(children: children),
            ),
          ),
        ],
      ),
    );
  }
}

/// Grouped list like the iOS Settings app, or a Material card with tiles.
class AppSection extends StatelessWidget {
  const AppSection({required this.children, this.header, super.key});

  final String? header;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (isApplePlatform) {
      return CupertinoListSection.insetGrouped(
        margin: const EdgeInsets.only(bottom: 16),
        backgroundColor: theme.scaffoldBackgroundColor,
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainer,
          borderRadius: BorderRadius.circular(12),
        ),
        header: header == null ? null : Text(header!.toUpperCase()),
        children: children,
      );
    }
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header case final text?)
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
              child: Text(text, style: theme.textTheme.titleSmall),
            ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }
}

/// Row inside an [AppSection]; shows a chevron when it navigates.
class AppListTile extends StatelessWidget {
  const AppListTile({
    required this.title,
    this.onTap,
    this.subtitle,
    this.trailing,
    super.key,
  });

  final String title;
  final VoidCallback? onTap;
  final String? subtitle;

  /// Replaces the default chevron when set.
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    if (isApplePlatform) {
      return CupertinoListTile(
        title: Text(
          title,
          style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
        ),
        subtitle: subtitle == null ? null : Text(subtitle!),
        trailing:
            trailing ??
            // Material chevron: the Cupertino icon font is not bundled
            // (cupertino_icons not approved), its glyph would render as "?".
            (onTap == null
                ? null
                : Icon(
                    Icons.chevron_right,
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  )),
        onTap: onTap,
      );
    }
    return ListTile(
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing:
          trailing ?? (onTap == null ? null : const Icon(Icons.chevron_right)),
      onTap: onTap,
    );
  }
}

/// Segmented choice: iOS sliding control or Material segmented button.
class AppSegmented<T extends Object> extends StatelessWidget {
  const AppSegmented({
    required this.labels,
    required this.selected,
    required this.onChanged,
    super.key,
  });

  final Map<T, String> labels;
  final T selected;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    if (isApplePlatform) {
      return CupertinoSlidingSegmentedControl<T>(
        groupValue: selected,
        onValueChanged: (value) {
          if (value != null) onChanged(value);
        },
        children: {
          for (final MapEntry(:key, :value) in labels.entries)
            key: Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(value),
            ),
        },
      );
    }
    return SegmentedButton<T>(
      segments: [
        for (final MapEntry(:key, :value) in labels.entries)
          ButtonSegment(value: key, label: Text(value)),
      ],
      selected: {selected},
      onSelectionChanged: (selection) => onChanged(selection.first),
    );
  }
}

/// Floating, blurred capsule tab bar in the spirit of iOS Liquid Glass.
/// shortcut: blur + translucency only, no real light refraction; revisit when Flutter
/// ships native Liquid Glass widgets.
class GlassTabBar extends StatelessWidget {
  const GlassTabBar({
    required this.items,
    required this.currentIndex,
    required this.onTap,
    super.key,
  });

  final List<({IconData icon, IconData activeIcon, String label})> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: Center(
        heightFactor: 1,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: scheme.surfaceContainer.withValues(alpha: 0.72),
                  borderRadius: BorderRadius.circular(32),
                  border: Border.all(
                    color: scheme.onSurface.withValues(alpha: 0.08),
                  ),
                ),
                child: Row(
                  children: [
                    for (final (index, item) in items.indexed)
                      Expanded(
                        child: _GlassTab(
                          item: item,
                          selected: index == currentIndex,
                          onTap: () => onTap(index),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassTab extends StatelessWidget {
  const _GlassTab({
    required this.item,
    required this.selected,
    required this.onTap,
  });

  final ({IconData icon, IconData activeIcon, String label}) item;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = selected ? scheme.primary : scheme.onSurfaceVariant;
    return Semantics(
      button: true,
      selected: selected,
      label: item.label,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          height: 60,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(selected ? item.activeIcon : item.icon, color: color),
              const SizedBox(height: 2),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
