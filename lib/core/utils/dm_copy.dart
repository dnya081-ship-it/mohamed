import 'package:flutter/widgets.dart';
import 'package:usermanager/l10n/app_localizations.dart';

/// Department-manager UI copy (extends existing l10n without blocking gen).
class DmCopy {
  const DmCopy._();

  static bool _ar(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar';

  static String deptDashboard(BuildContext context) =>
      _ar(context) ? 'لوحة تحكم القسم' : 'Department dashboard';

  static String staffPerformance(BuildContext context) =>
      _ar(context) ? 'أداء الموظفين' : 'Staff performance';

  static String needsAction(BuildContext context) =>
      _ar(context) ? 'يحتاج إلى إجراء' : 'Needs action';

  static String assigned(BuildContext context) =>
      _ar(context) ? 'مسندة' : 'Assigned';

  static String done(BuildContext context) =>
      _ar(context) ? 'منجزة' : 'Done';

  static String stuck(BuildContext context) =>
      _ar(context) ? 'متعثرة' : 'Stuck';

  static String overdue(BuildContext context) =>
      _ar(context) ? 'متأخرة' : 'Overdue';

  static String awaitingReview(BuildContext context) =>
      _ar(context) ? 'بانتظار المراجعة' : 'Awaiting review';

  static String completionRate(BuildContext context) =>
      _ar(context) ? 'معدل الإنجاز' : 'Completion rate';

  static String neu(BuildContext context) =>
      _ar(context) ? 'جديدة' : 'New';

  static String approved(BuildContext context) =>
      _ar(context) ? 'معتمدة' : 'Approved';

  static String rejected(BuildContext context) =>
      _ar(context) ? 'مرفوضة' : 'Rejected';

  static String returned(BuildContext context) =>
      _ar(context) ? 'معادة للاستكمال' : 'Returned';

  static String seeEmployee(BuildContext context) =>
      _ar(context) ? 'عرض الموظف' : 'View employee';

  static String outgoingRequests(BuildContext context) =>
      _ar(context) ? 'الطلبات الصادرة' : 'Outgoing requests';

  static String incomingRequests(BuildContext context) =>
      _ar(context) ? 'الطلبات الواردة' : 'Incoming requests';

  static String approve(BuildContext context) =>
      _ar(context) ? 'موافقة' : 'Approve';

  static String reject(BuildContext context) =>
      _ar(context) ? 'رفض' : 'Reject';

  static String assignHelper(BuildContext context) =>
      _ar(context) ? 'تعيين مساعد' : 'Assign helper';

  static String shareReadonly(BuildContext context) =>
      _ar(context) ? 'مشاركة للعرض فقط' : 'Share (read only)';

  static String shareCopied(BuildContext context) => _ar(context)
      ? 'تم نسخ رابط العرض فقط'
      : 'Read-only share link copied';

  static String shareBackendNote(BuildContext context) => _ar(context)
      ? 'المشاركة الحقيقية تتطلب دعم Backend لروابط العرض فقط.'
      : 'Live share links require Backend support for read-only tokens.';

  static String filters(BuildContext context) =>
      _ar(context) ? 'تصفية' : 'Filters';

  static String filterStatus(BuildContext context) =>
      _ar(context) ? 'الحالة' : 'Status';

  static String filterPriority(BuildContext context) =>
      _ar(context) ? 'الأولوية' : 'Priority';

  static String clearFilters(BuildContext context) =>
      _ar(context) ? 'عرض الكل' : 'Show all';

  static String openTasks(BuildContext context) =>
      _ar(context) ? 'مهام القسم' : 'Department tasks';

  static String emptyActionQueue(BuildContext context) => _ar(context)
      ? 'لا توجد مهام تحتاج إجراء الآن'
      : 'No tasks need action right now';

  static String emptyStaff(BuildContext context) =>
      _ar(context) ? 'لا يوجد موظفون في القسم' : 'No employees in department';

  static String drawerActions(BuildContext context) =>
      _ar(context) ? 'إجراءات' : 'Actions';

  static String employeeFile(BuildContext context) =>
      _ar(context) ? 'ملف الموظف' : 'Employee file';

  static String assignedTasks(BuildContext context) =>
      _ar(context) ? 'المهام المسندة' : 'Assigned tasks';

  static String noAssignedTasks(BuildContext context) =>
      _ar(context) ? 'لا توجد مهام مسندة لهذا الموظف' : 'No tasks assigned to this employee';

  static String decideAssistance(BuildContext context) =>
      _ar(context) ? 'قرار مدير القسم' : 'Manager decision';

  static String reasonOptional(AppLocalizations l10n) => l10n.rejectReasonLabel;
}
