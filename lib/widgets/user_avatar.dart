import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/widgets/local_file_image_stub.dart'
    if (dart.library.io) 'package:usermanager/widgets/local_file_image_io.dart'
    as local_file;

/// Resolves network, blob (web picker), or local-file avatar URLs.
ImageProvider? userAvatarImageProvider(String? avatarUrl) {
  if (avatarUrl == null || avatarUrl.trim().isEmpty) return null;
  final value = avatarUrl.trim();
  if (value.startsWith('http://') ||
      value.startsWith('https://') ||
      value.startsWith('blob:')) {
    return NetworkImage(value);
  }
  if (kIsWeb) return null;
  final path = value.startsWith('file://')
      ? Uri.parse(value).toFilePath()
      : value;
  return local_file.localFileImageProvider(path);
}

/// Shared avatar that reflects the signed-in user's photo or initials.
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.user,
    this.radius = 24,
    this.backgroundColor,
    this.foregroundColor,
    this.borderRadius,
    this.border,
  });

  final UserModel user;
  final double radius;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final BorderRadius? borderRadius;
  final BoxBorder? border;

  @override
  Widget build(BuildContext context) {
    final image = userAvatarImageProvider(user.avatarUrl);
    final bg = backgroundColor ?? AppColors.brand.withValues(alpha: 0.15);
    final fg = foregroundColor ?? AppColors.brand;
    final size = radius * 2;
    final shape = borderRadius ?? BorderRadius.circular(radius);

    Widget initials() => Text(
          user.initials,
          style: TextStyle(
            color: fg,
            fontWeight: FontWeight.w800,
            fontSize: radius * 0.72,
          ),
        );

    final content = image == null
        ? initials()
        : Image(
            image: image,
            width: size,
            height: size,
            fit: BoxFit.cover,
            gaplessPlayback: true,
            errorBuilder: (_, _, _) => Center(child: initials()),
          );

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: borderRadius == null ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: borderRadius == null ? null : shape,
        border: border,
      ),
      clipBehavior: Clip.antiAlias,
      child: content,
    );
  }
}
