import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/theme/app_colors.dart';
import 'package:usermanager/core/utils/gm_copy.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/user_model.dart';
import 'package:usermanager/providers/workspace_provider.dart';

Future<bool> showGmSendNoteSheet({
  required BuildContext context,
  required UserModel from,
  int? initialDepartmentId,
}) async {
  final workspace = context.read<WorkspaceProvider>();
  final departments = workspace.departments;
  if (departments.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(GmCopy.noDepartmentHead(context))),
    );
    return false;
  }

  var deptId = initialDepartmentId ?? departments.first.id;
  if (!departments.any((d) => d.id == deptId)) {
    deptId = departments.first.id;
  }
  final controller = TextEditingController();
  var busy = false;

  final result = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.card(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
    ),
    builder: (context) {
      final l10n = AppLocalizations.of(context);
      return StatefulBuilder(
        builder: (context, setModal) {
          final head = workspace.headForDepartment(deptId);
          return Padding(
            padding: EdgeInsets.only(
              left: 16,
              right: 16,
              top: 12,
              bottom: MediaQuery.viewInsetsOf(context).bottom + 16,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderOf(context),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  GmCopy.sendNoteToHead(context),
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 17,
                    color: AppColors.textPrimaryOf(context),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  GmCopy.selectDepartment(context),
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 12,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: 6),
                DropdownButtonFormField<int>(
                  initialValue: deptId,
                  items: [
                    for (final d in departments)
                      DropdownMenuItem(value: d.id, child: Text(d.name)),
                  ],
                  onChanged: busy
                      ? null
                      : (v) {
                          if (v == null) return;
                          setModal(() => deptId = v);
                        },
                  decoration: const InputDecoration(),
                ),
                const SizedBox(height: 10),
                Text(
                  head == null
                      ? GmCopy.noDepartmentHead(context)
                      : '${GmCopy.departmentHead(context)}: ${head.name}',
                  style: TextStyle(
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: controller,
                  maxLines: 4,
                  enabled: !busy,
                  decoration: InputDecoration(
                    hintText: GmCopy.noteHint(context),
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: busy || head == null
                      ? null
                      : () async {
                          final text = controller.text.trim();
                          if (text.isEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(GmCopy.noteRequired(context)),
                              ),
                            );
                            return;
                          }
                          setModal(() => busy = true);
                          try {
                            await workspace.sendGmNoteToDepartmentHead(
                              from: from,
                              departmentId: deptId,
                              body: text,
                            );
                            if (!context.mounted) return;
                            Navigator.pop(context, true);
                          } catch (_) {
                            if (!context.mounted) return;
                            setModal(() => busy = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(l10n.profileSaveFailed),
                              ),
                            );
                          }
                        },
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.brand,
                    foregroundColor: Colors.white,
                    minimumSize: const Size.fromHeight(50),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: busy
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(l10n.sendNoteAction),
                ),
              ],
            ),
          );
        },
      );
    },
  );

  controller.dispose();
  return result == true;
}
