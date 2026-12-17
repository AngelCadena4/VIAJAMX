import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';
import '../services/local_database.dart';

class AppState extends ChangeNotifier {
  final LocalDatabase database;
  AppState({LocalDatabase? database}) : database = database ?? LocalDatabase();
  Account? account;
  Set<String> favorites = {};
  List<Trip> trips = [];
  bool ready = false;
  String? startupError;
  Future<void> initialize() async {
    try {
      await Future.delayed(const Duration(milliseconds: 950));
      final prefs = await SharedPreferences.getInstance();
      final id = prefs.getInt('account_id');
      if (id != null) {
        final saved = await database.account(id);
        if (saved != null) await _session(saved);
      }
    } catch (_) {
      startupError =
          'No se pudo abrir la base de datos local. Intenta de nuevo.';
    }
    ready = true;
    notifyListeners();
  }

  Future<void> retry() async {
    ready = false;
    startupError = null;
    notifyListeners();
    await initialize();
  }

  Future<void> _session(Account user) async {
    final loadedFavorites = await database.favorites(user.id);
    final loadedTrips = await database.trips(user.id);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt('account_id', user.id);
    account = user;
    favorites = loadedFavorites;
    trips = loadedTrips;
    notifyListeners();
  }

  Future<void> login(String email, String password) async =>
      _session(await database.login(email, password));
  Future<void> register(String name, String email, String password) async =>
      _session(await database.register(name, email, password));
  Future<void> demo() async => _session(await database.demo());
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('account_id');
    account = null;
    favorites = {};
    trips = [];
    notifyListeners();
  }

  Future<void> toggleFavorite(String id) async {
    final user = account;
    if (user == null) return;
    final selected = !favorites.contains(id);
    // Update immediately; restore if persistence fails.
    selected ? favorites.add(id) : favorites.remove(id);
    notifyListeners();
    try {
      await database.setFavorite(user.id, id, selected);
    } catch (_) {
      selected ? favorites.remove(id) : favorites.add(id);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> saveTrip(Trip trip) async {
    final user = account;
    if (user == null) return;
    await database.saveTrip(user.id, trip);
    trips = await database.trips(user.id);
    notifyListeners();
  }

  Future<void> deleteTrip(int id) async {
    final user = account;
    if (user == null) return;
    await database.deleteTrip(user.id, id);
    trips = await database.trips(user.id);
    notifyListeners();
  }

  Future<void> updateName(String name) async {
    final user = account;
    if (user == null) return;
    account = await database.updateProfile(user.id, name, user.photo);
    notifyListeners();
  }

  Future<void> choosePhoto() async {
    final user = account;
    if (user == null) return;
    final img = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 900,
      imageQuality: 85,
    );
    if (img == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final path = p.join(
      dir.path,
      'avatar_${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg',
    );
    await File(img.path).copy(path);
    account = await database.updateProfile(user.id, user.name, path);
    notifyListeners();
    if (user.photo != null) {
      try {
        await File(user.photo!).delete();
      } catch (_) {}
    }
  }

  Future<void> removePhoto() async {
    final user = account;
    if (user == null) return;
    account = await database.updateProfile(user.id, user.name, null);
    notifyListeners();
    if (user.photo != null) {
      try {
        await File(user.photo!).delete();
      } catch (_) {}
    }
  }
}
