import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:usermanager/core/network/api_client.dart';
import 'package:usermanager/l10n/app_localizations.dart';
import 'package:usermanager/models/task_model.dart';
import 'package:usermanager/services/api_service.dart';
import 'package:usermanager/services/task_service.dart';
import 'package:usermanager/widgets/incoming_task_bottom_sheet.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    await initializeDateFormatting('en');
    await initializeDateFormatting('ar');
  });

  testWidgets('IncomingTaskBottomSheet shows title and swipe label', (
    tester,
  ) async {
    final task = TaskModel(
      id: 1,
      title: 'Build Employee Task API Integration',
      description: 'Wire Laravel Sanctum endpoints.',
      assignedBy: 'Omar Faris',
      assignedByTitle: 'IT Department Lead',
      priority: 'high',
      dueDate: DateTime.now().add(const Duration(hours: 4)),
      status: 'pending',
      branchTag: 'feat/api-sanctum',
      estimateLabel: '2.5 hrs',
      kpiPoints: 120,
    );
    final api = ApiService(ApiClient(readToken: () async => null));
    final service = TaskService(api: api, demoMode: true);

    await tester.pumpWidget(
      Provider<TaskService>.value(
        value: service,
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) => Scaffold(
              body: Center(
                child: ElevatedButton(
                  onPressed: () => IncomingTaskBottomSheet.show(context, task),
                  child: const Text('open'),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('open'));
    // Pulse animation never settles — pump frames instead of pumpAndSettle.
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Build Employee Task API Integration'), findsOneWidget);
    expect(find.text('Swipe to Accept Task'), findsOneWidget);
    expect(find.text('Decline Task'), findsOneWidget);
    expect(find.text('NEW TASK INCOMING'), findsOneWidget);
  });
}
