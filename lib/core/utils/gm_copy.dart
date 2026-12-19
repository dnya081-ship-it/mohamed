import 'package:flutter/widgets.dart';

/// General Manager UI copy (AR/EN) without blocking l10n gen.
class GmCopy {
  const GmCopy._();

  static bool _ar(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar';

  static String companyDashboard(BuildContext context) =>
      _ar(context) ? 'لوحة تحكم الشركة' : 'Company dashboard';

  static String readOnlyBadge(BuildContext context) =>
      _ar(context) ? 'مشاهدة فقط' : 'Read only';

  static String departmentsCompare(BuildContext context) =>
      _ar(context) ? 'مقارنة الأقسام' : 'Departments comparison';

  static String companyNeedsAttention(BuildContext context) =>
      _ar(context) ? 'يحتاج متابعة على مستوى الشركة' : 'Needs company attention';

  static String sendNoteToHead(BuildContext context) =>
      _ar(context) ? 'إرسال ملاحظة لرئيس القسم' : 'Send note to department head';

  static String noteHint(BuildContext context) => _ar(context)
      ? 'اكتب ملاحظتك لرئيس القسم…'
      : 'Write your note to the department head…';

  static String noteSent(BuildContext context) =>
      _ar(context) ? 'تم إرسال الملاحظة' : 'Note sent';

  static String selectDepartment(BuildContext context) =>
      _ar(context) ? 'اختر القسم' : 'Select department';

  static String departmentHead(BuildContext context) =>
      _ar(context) ? 'رئيس القسم' : 'Department head';

  static String recentNotes(BuildContext context) =>
      _ar(context) ? 'الملاحظات المرسلة' : 'Sent notes';

  static String emptyNotes(BuildContext context) =>
      _ar(context) ? 'لا توجد ملاحظات مرسلة بعد' : 'No notes sent yet';

  static String drawerActions(BuildContext context) =>
      _ar(context) ? 'إجراءات' : 'Actions';

  static String companyTasks(BuildContext context) =>
      _ar(context) ? 'مهام الشركة' : 'Company tasks';

  static String viewDepartment(BuildContext context) =>
      _ar(context) ? 'عرض القسم' : 'View department';

  static String noDepartmentHead(BuildContext context) =>
      _ar(context) ? 'لا يوجد رئيس قسم مسجّل' : 'No department head on file';

  static String noteRequired(BuildContext context) =>
      _ar(context) ? 'الملاحظة مطلوبة' : 'Note is required';
}
