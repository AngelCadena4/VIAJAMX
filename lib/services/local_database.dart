import 'dart:convert';
import 'dart:math';
import 'package:crypto/crypto.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';
import '../models/models.dart';

class LocalDatabase {
  Database? _db;
  Future<Database> get db async {
    if (_db != null) return _db!;
    _db = await openDatabase(
      p.join(await getDatabasesPath(), 'viajamx.db'),
      version: 1,
      onConfigure: (d) => d.execute('PRAGMA foreign_keys = ON'),
      onCreate: (d, _) async {
        await d.execute(
          'CREATE TABLE accounts(id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL, email TEXT UNIQUE NOT NULL, salt TEXT NOT NULL, digest TEXT NOT NULL, photo TEXT)',
        );
        await d.execute(
          'CREATE TABLE favorites(user_id INTEGER NOT NULL REFERENCES accounts(id) ON DELETE CASCADE, destination_id TEXT NOT NULL, PRIMARY KEY(user_id,destination_id))',
        );
        await d.execute(
          'CREATE TABLE trips(id INTEGER PRIMARY KEY AUTOINCREMENT, user_id INTEGER NOT NULL REFERENCES accounts(id) ON DELETE CASCADE, destination_id TEXT NOT NULL, start_date TEXT NOT NULL, end_date TEXT NOT NULL, budget REAL NOT NULL, travelers INTEGER NOT NULL, notes TEXT NOT NULL)',
        );
      },
    );
    return _db!;
  }

  String _digest(String password, String salt) =>
      sha256.convert(utf8.encode('$salt:$password')).toString();
  String _salt() =>
      base64UrlEncode(List.generate(24, (_) => Random.secure().nextInt(256)));
  Future<Account?> account(int id) async {
    final rows = await (await db).query(
      'accounts',
      where: 'id = ?',
      whereArgs: [id],
    );
    return rows.isEmpty ? null : Account.fromMap(rows.first);
  }

  Future<Account> register(String name, String email, String password) async {
    final database = await db;
    final normalized = email.trim().toLowerCase();
    final rows = await database.query(
      'accounts',
      where: 'email = ?',
      whereArgs: [normalized],
    );
    if (rows.isNotEmpty) {
      throw const FormatException('Este correo ya está registrado.');
    }
    final salt = _salt();
    final id = await database.insert('accounts', {
      'name': name.trim(),
      'email': normalized,
      'salt': salt,
      'digest': _digest(password, salt),
    });
    return (await account(id))!;
  }

  Future<Account> login(String email, String password) async {
    final rows = await (await db).query(
      'accounts',
      where: 'email = ?',
      whereArgs: [email.trim().toLowerCase()],
    );
    if (rows.isEmpty ||
        rows.first['digest'] !=
            _digest(password, rows.first['salt'] as String)) {
      throw const FormatException('Correo o contraseña incorrectos.');
    }
    return Account.fromMap(rows.first);
  }

  Future<Account> demo() async {
    final database = await db;
    final rows = await database.query(
      'accounts',
      where: 'email = ?',
      whereArgs: ['demo@viajamx.local'],
    );
    if (rows.isNotEmpty) return Account.fromMap(rows.first);
    return register('Viajero', 'demo@viajamx.local', _salt());
  }

  Future<Account> updateProfile(int id, String name, String? photo) async {
    await (await db).update(
      'accounts',
      {'name': name.trim(), 'photo': photo},
      where: 'id = ?',
      whereArgs: [id],
    );
    return (await account(id))!;
  }

  Future<Set<String>> favorites(int userId) async {
    final rows = await (await db).query(
      'favorites',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
    return rows.map((m) => m['destination_id'] as String).toSet();
  }

  Future<void> setFavorite(int userId, String id, bool selected) async {
    final database = await db;
    if (selected) {
      await database.insert(
          'favorites',
          {
            'user_id': userId,
            'destination_id': id,
          },
          conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await database.delete(
        'favorites',
        where: 'user_id = ? AND destination_id = ?',
        whereArgs: [userId, id],
      );
    }
  }

  Future<List<Trip>> trips(int userId) async {
    final rows = await (await db).query(
      'trips',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'start_date ASC',
    );
    return rows.map(Trip.fromMap).toList();
  }

  Future<void> saveTrip(int userId, Trip trip) async {
    final database = await db;
    if (trip.id == null) {
      await database.insert('trips', trip.toMap(userId));
    } else {
      await database.update(
        'trips',
        trip.toMap(userId),
        where: 'id = ? AND user_id = ?',
        whereArgs: [trip.id, userId],
      );
    }
  }

  Future<void> deleteTrip(int userId, int id) async {
    await (await db).delete(
      'trips',
      where: 'id = ? AND user_id = ?',
      whereArgs: [id, userId],
    );
  }
}
