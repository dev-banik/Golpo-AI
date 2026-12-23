import 'package:flutter/material.dart';

/// Large colourful dashboard tile with an icon and a label.
class BigActionTile extends StatelessWidget {
  const BigActionTile({
    super.key,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
    this.subtitle,
  });

  final IconData icon;
  final String label;
  final String? subtitle;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fg = color.computeLuminance() > 0.5 ? const Color(0xFF2B1D16) : Colors.white;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: color,
        borderRadius: BorderRadius.circular(24),
        elevation: 2,
        child: InkWell(
          borderRadius: BorderRadius.circular(24),
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 120),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(icon, size: 44, color: fg),
                  const SizedBox(height: 10),
                  Text(
                    label,
                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: fg, height: 1.3),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 4),
                    Text(subtitle!, style: TextStyle(fontSize: 16, color: fg.withValues(alpha: 0.9))),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-width primary action button with icon, used at the bottom of screens.
class BigPrimaryButton extends StatelessWidget {
  const BigPrimaryButton({super.key, required this.label, required this.icon, required this.onPressed});
  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton.icon(
        onPressed: onPressed,
        style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(68)),
        icon: Icon(icon, size: 30),
        label: Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w700),
        ),
      ),
    );
  }
}

/// A section header with generous spacing.
class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.icon});
  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 18, bottom: 8),
      child: Row(
        children: [
          if (icon != null) ...[
            Icon(icon, size: 26, color: Theme.of(context).colorScheme.primary),
            const SizedBox(width: 8),
          ],
          Expanded(child: Text(text, style: Theme.of(context).textTheme.titleLarge)),
        ],
      ),
    );
  }
}
