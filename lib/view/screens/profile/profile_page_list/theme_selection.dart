import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../data/providers/theme_provider.dart';

/// Theme options section that expands
class ThemeOptionsSection extends StatelessWidget {
  final VoidCallback onThemeSelected;
  final Function(ThemeMode, Offset) onThemeTapped;

  const ThemeOptionsSection({
    Key? key,
    required this.onThemeSelected,
    required this.onThemeTapped,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildThemeOption(
          context,
          Icons.light_mode,
          "Light",
          ThemeMode.light,
        ),
        _buildThemeOption(
          context,
          Icons.dark_mode,
          "Dark",
          ThemeMode.dark,
        ),
        _buildThemeOption(
          context,
          Icons.phone_android,
          "System Default",
          ThemeMode.system,
        ),
      ],
    );
  }

  Widget _buildThemeOption(BuildContext context, IconData icon, String text, ThemeMode themeMode) {
    return Builder(
      builder: (context) {
        return ListTile(
          contentPadding: const EdgeInsets.only(left: 48),
          leading: Icon(icon),
          title: Text(text),
          onTap: () {
            // Get the tap position for the animation
            final RenderBox renderBox = context.findRenderObject() as RenderBox;
            final position = renderBox.localToGlobal(Offset(renderBox.size.width / 2, renderBox.size.height / 2));
            onThemeTapped(themeMode, position);
            onThemeSelected();
          },
        );
      },
    );
  }
}
class ThemeOptionTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final VoidCallback onTap;

  const ThemeOptionTile({
    required this.icon,
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 20),
      title: Text(title, style: const TextStyle(fontSize: 14)),
      onTap: onTap,
    );
  }
}