import 'package:flutter/material.dart';
import 'package:nextstep/api/user_db/user_class.dart' as user_db;
import 'package:nextstep/ui/entry_point.dart';

List<Color> getGradientColorsForRole(final UserRole _currentUserRole) {
    switch (_currentUserRole) {
      case UserRole.student:
        return [Colors.blue, Colors.purple];
      case UserRole.visitor:
        return [Colors.orange, Colors.pink];
      case UserRole.schoolAdmin:
        return [Colors.green, Colors.teal];
      case UserRole.sysAdmin:
        return [Colors.red, Colors.deepOrange];
      default:
        return [Colors.grey, Colors.blueGrey];
    }
  }