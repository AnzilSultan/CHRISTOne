import 'package:cached_network_image/cached_network_image.dart';
import 'package:christone/core/extensions/string_extensions.dart';
import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  final String? imageUrl;
  final String? name;
  final double size;
  final VoidCallback? onTap;

  const UserAvatar({
    super.key,
    this.imageUrl,
    this.name,
    this.size = 40,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final radius = size / 2;

    final Widget avatar = CircleAvatar(
      radius: radius,
      backgroundColor: theme.colorScheme.primaryContainer,
      child: _buildContent(theme),
    );

    if (onTap != null) {
      return InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: avatar,
      );
    }

    return avatar;
  }

  Widget _buildContent(ThemeData theme) {
    if (imageUrl != null && imageUrl!.isNotEmpty) {
      return ClipOval(
        child: CachedNetworkImage(
          imageUrl: imageUrl!,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (context, url) => _buildInitialsOrIcon(theme),
          errorWidget: (context, url, error) => _buildInitialsOrIcon(theme),
        ),
      );
    }

    return _buildInitialsOrIcon(theme);
  }

  Widget _buildInitialsOrIcon(ThemeData theme) {
    if (name != null && name!.trim().isNotEmpty) {
      final initials = name!.initials;
      if (initials.isNotEmpty) {
        return Text(
          initials,
          style: theme.textTheme.titleMedium?.copyWith(
            color: theme.colorScheme.onPrimaryContainer,
            fontWeight: FontWeight.bold,
          ),
        );
      }
    }
    return Icon(
      Icons.person,
      size: size * 0.6,
      color: theme.colorScheme.onPrimaryContainer,
    );
  }
}
