import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/providers/auth_provider.dart';
import 'package:usermanager/widgets/codex_ambient_background.dart';
import 'package:usermanager/widgets/codex_list_divider.dart';
import 'package:usermanager/widgets/user_avatar.dart';

/// Editable profile for the currently signed-in user only.
class EmployeeProfileScreen extends StatefulWidget {
  const EmployeeProfileScreen({super.key});

  @override
  State<EmployeeProfileScreen> createState() => _EmployeeProfileScreenState();
}

class _EmployeeProfileScreenState extends State<EmployeeProfileScreen> {
  final _nameController = TextEditingController();
  final _picker = ImagePicker();

  var _editing = false;
  String? _pendingAvatarPath;
  String? _nameError;

  @override
  void initState() {
    super.initState();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      _nameController.text = user.name;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _enterEdit(UserModel user) {
    setState(() {
      _editing = true;
      _pendingAvatarPath = null;
      _nameError = null;
      _nameController.text = user.name;
    });
  }

  void _cancelEdit(UserModel user) {
    setState(() {
      _editing = false;
      _pendingAvatarPath = null;
      _nameError = null;
      _nameController.text = user.name;
    });
  }

  Future<void> _pickImage(ImageSource source) async {
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      setState(() => _pendingAvatarPath = file.path);
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.profileImagePickFailed)),
      );
    }
  }

  Future<void> _showImageSourceSheet() async {
    final l10n = AppLocalizations.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: AppColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ...codexDividedChildren([
                ListTile(
                  leading: const Icon(Icons.photo_library_outlined),
                  title: Text(l10n.profilePickGallery),
                  onTap: () {
                    Navigator.pop(context);
                    unawaited(_pickImage(ImageSource.gallery));
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.photo_camera_outlined),
                  title: Text(l10n.profilePickCamera),
                  onTap: () {
                    Navigator.pop(context);
                    unawaited(_pickImage(ImageSource.camera));
                  },
                ),
              ]),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _nameError = l10n.profileNameRequired);
      return;
    }

    final auth = context.read<AuthProvider>();
    final ok = await auth.updateProfile(
      name: name,
      avatarFilePath: _pendingAvatarPath,
    );
    if (!mounted) return;

    if (!ok) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(auth.errorMessage ?? l10n.profileSaveFailed),
        ),
      );
      return;
    }

    setState(() {
      _editing = false;
      _pendingAvatarPath = null;
      _nameError = null;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.profileSaveSuccess)),
    );
  }

  UserModel _previewUser(UserModel user) {
    if (!_editing) return user;
    return user.copyWith(
      name: _nameController.text.trim().isEmpty
          ? user.name
          : _nameController.text.trim(),
      avatarUrl: _pendingAvatarPath ?? user.avatarUrl,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final auth = context.watch<AuthProvider>();
    final user = auth.user;
    final theme = Theme.of(context);

    if (user == null) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.profileTitle)),
        body: Center(child: Text(l10n.noActiveSession)),
      );
    }

    final preview = _previewUser(user);
    final lockedColor = AppColors.textSecondaryOf(context);

    return Scaffold(
      backgroundColor: AppColors.canvas(context),
      appBar: AppBar(
        title: Text(l10n.profileTitle),
      ),
      body: CodexAmbientBackground(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
          children: [
            Center(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  UserAvatar(
                    user: preview,
                    radius: 52,
                    backgroundColor: AppColors.brand.withValues(alpha: 0.12),
                    border: Border.all(
                      color: AppColors.brand.withValues(alpha: 0.35),
                      width: 2,
                    ),
                  ),
                  if (_editing)
                    PositionedDirectional(
                      bottom: 0,
                      end: 0,
                      child: Material(
                        color: AppColors.brand,
                        shape: const CircleBorder(),
                        child: InkWell(
                          customBorder: const CircleBorder(),
                          onTap: auth.isLoading
                              ? null
                              : () => unawaited(_showImageSourceSheet()),
                          child: const SizedBox(
                            width: 40,
                            height: 40,
                            child: Icon(
                              Icons.camera_alt_rounded,
                              color: Colors.white,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Center(
              child: Text(
                _editing
                    ? l10n.profilePictureHint
                    : l10n.profilePictureLabel,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: lockedColor,
                ),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              l10n.profileEditableSection,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _nameController,
              enabled: _editing && !auth.isLoading,
              textCapitalization: TextCapitalization.words,
              onChanged: (_) {
                if (_nameError != null) {
                  setState(() => _nameError = null);
                } else {
                  setState(() {});
                }
              },
              decoration: InputDecoration(
                labelText: l10n.profileFullName,
                errorText: _nameError,
                filled: true,
                fillColor: _editing
                    ? AppColors.card(context)
                    : AppColors.card(context).withValues(alpha: 0.55),
              ),
            ),
            const SizedBox(height: 28),
            Text(
              l10n.profileReadonlySection,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 10),
            _LockedField(
              label: l10n.emailLabel,
              value: user.email,
            ),
            const SizedBox(height: 10),
            _LockedField(
              label: l10n.phoneLabel,
              value: user.phone?.trim().isNotEmpty == true
                  ? user.phone!
                  : l10n.profileValueUnavailable,
            ),
            if (user.username != null && user.username!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              _LockedField(
                label: l10n.profileUsername,
                value: user.username!,
              ),
            ],
            if (user.jobTitle != null && user.jobTitle!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              _LockedField(
                label: l10n.profileJobTitle,
                value: user.jobTitle!,
              ),
            ],
            if (user.departmentName != null &&
                user.departmentName!.trim().isNotEmpty) ...[
              const SizedBox(height: 10),
              _LockedField(
                label: l10n.profileDepartment,
                value: user.departmentName!,
              ),
            ],
            const SizedBox(height: 10),
            _LockedField(
              label: l10n.profileRole,
              value: user.roleDisplayLabel(
                fallback: l10n.dashboardRoleFallback,
              ),
            ),
            const SizedBox(height: 28),
            if (!_editing)
              FilledButton.icon(
                onPressed: auth.isLoading ? null : () => _enterEdit(user),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brand,
                  minimumSize: const Size.fromHeight(48),
                ),
                icon: const Icon(Icons.edit_rounded),
                label: Text(l10n.profileEditAction),
              )
            else ...[
              FilledButton(
                onPressed: auth.isLoading ? null : () => unawaited(_save()),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.brand,
                  minimumSize: const Size.fromHeight(48),
                ),
                child: auth.isLoading
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          color: Colors.white,
                        ),
                      )
                    : Text(l10n.profileSaveChanges),
              ),
              const SizedBox(height: 10),
              OutlinedButton(
                onPressed:
                    auth.isLoading ? null : () => _cancelEdit(user),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.brand,
                  side: const BorderSide(color: AppColors.brand),
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(l10n.cancelAction),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _LockedField extends StatelessWidget {
  const _LockedField({
    required this.label,
    required this.value,
  });

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final locked = AppColors.textSecondaryOf(context);
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        filled: true,
        fillColor: AppColors.card(context).withValues(alpha: 0.45),
        suffixIcon: Icon(Icons.lock_outline_rounded, size: 18, color: locked),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderOf(context)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: AppColors.borderOf(context)),
        ),
      ),
      child: Text(
        value,
        style: TextStyle(
          color: locked,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
