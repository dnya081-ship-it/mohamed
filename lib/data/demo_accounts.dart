import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/models/user_model.dart';

/// Local demo profiles for role UI testing. Not real credentials.
class DemoAccount {
  const DemoAccount({
    required this.label,
    required this.identifier,
    required this.user,
  });

  final String label;
  final String identifier;
  final UserModel user;
}

class DemoAccounts {
  const DemoAccounts._();

  /// Shared password for all demo emails (form login on Preview builds).
  static const password = '12345678';

  static const generalManager = DemoAccount(
    label: 'General Manager',
    identifier: 'demo.gm@codex.local',
    user: UserModel(
      id: 9001,
      name: 'Layla Al-Hassan',
      email: 'demo.gm@codex.local',
      role: UserRole.generalManager,
      departmentId: null,
    ),
  );

  static const departmentManager = DemoAccount(
    label: 'Department Manager',
    identifier: 'demo.dm@codex.local',
    user: UserModel(
      id: 9002,
      name: 'Omar Faris',
      email: 'demo.dm@codex.local',
      role: UserRole.departmentManager,
      departmentId: 12,
      departmentName: 'Information Technology',
    ),
  );

  static const employee = DemoAccount(
    label: 'Employee',
    identifier: 'demo.emp@codex.local',
    user: UserModel(
      id: 9003,
      name: 'Sarah Jenkins',
      email: 'demo.emp@codex.local',
      phone: '+966500000003',
      role: UserRole.employee,
      departmentId: 12,
      departmentName: 'Information Technology',
      jobTitle: 'Flutter Developer',
    ),
  );

  /// Returns the demo account when [identifier] + [password] match.
  static DemoAccount? matchCredentials({
    required String identifier,
    required String password,
  }) {
    if (password != DemoAccounts.password) return null;
    return findByIdentifier(identifier);
  }

  static const all = <DemoAccount>[
    generalManager,
    departmentManager,
    employee,
  ];

  static DemoAccount? findByIdentifier(String identifier) {
    final key = identifier.trim().toLowerCase();
    for (final account in all) {
      if (account.identifier.toLowerCase() == key) return account;
    }
    return null;
  }
}
