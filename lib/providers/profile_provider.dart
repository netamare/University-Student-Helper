import 'package:flutter/material.dart';

import '../models/profile_model.dart';
import '../services/hive_service.dart';

class ProfileProvider extends ChangeNotifier {
  ProfileModel _profile = ProfileModel.empty;

  ProfileModel get profile => _profile;

  Future<void> load() async {
    final box = HiveService.box(HiveService.profileBox);
    final data = box.get('student');
    _profile = data is Map ? ProfileModel.fromMap(data) : ProfileModel.empty;
    notifyListeners();
  }

  Future<void> save(ProfileModel profile) async {
    _profile = profile;
    await HiveService.box(HiveService.profileBox).put('student', profile.toMap());
    notifyListeners();
  }
}
