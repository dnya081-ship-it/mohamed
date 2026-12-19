import 'package:usermanager/core/auth/user_role.dart';
import 'package:usermanager/core/constants/app_routes.dart';
import 'package:usermanager/models/user_model.dart';

/// Resolves the post-login home route from the authenticated (or demo) user.
class RoleHome {
  const RoleHome._();

  static String routeFor(UserModel? user) {
    return switch (user?.role) {
      UserRole.employee => AppRoutes.employeeHome,
      UserRole.departmentManager => AppRoutes.departmentManagerHome,
      UserRole.generalManager => AppRoutes.generalManagerHome,
      null => AppRoutes.home,
    };
  }
}
