/// Official CODEX roles. Values match the future Laravel `role` field.
enum UserRole {
  generalManager('general_manager'),
  departmentManager('department_manager'),
  employee('employee');

  const UserRole(this.apiValue);

  final String apiValue;

  static UserRole? tryParse(Object? raw) {
    if (raw == null) return null;
    final value = raw.toString().trim().toLowerCase();
    if (value.isEmpty) return null;
    for (final role in UserRole.values) {
      if (role.apiValue == value) return role;
    }
    // Tolerant aliases until the API contract is finalized.
    return switch (value) {
      'gm' || 'general-manager' || 'generalmanager' => UserRole.generalManager,
      'dm' ||
      'department-manager' ||
      'departmentmanager' ||
      'manager' => UserRole.departmentManager,
      'emp' || 'staff' || 'user' => UserRole.employee,
      _ => null,
    };
  }

  bool get isGeneralManager => this == UserRole.generalManager;
  bool get isDepartmentManager => this == UserRole.departmentManager;
  bool get isEmployee => this == UserRole.employee;
}
