//package di flutter e dart
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DBManager {
  static Future<Database> apriDatabase() async {
    // Ottiene la cartella predefinita dei database
    final percorso = await getDatabasesPath();

    // Crea il percorso completo del database
    final database = join(percorso, 'agenda.db');

    // Apre il database oppure lo crea se non esiste
    return openDatabase(
      database,
      version: 1,

      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE attivita (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nome VARCHAR(45) NOT NULL,
            descrizione VARCHAR(150),
            luogo VARCHAR(100),
            dataInizio TEXT NOT NULL,
            durata INTEGER NOT NULL,
            colore VARCHAR(6) DEFAULT 'FFFFFF'
          );
        ''');

        await db.execute('''
          CREATE TABLE impostazioni (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tema TEXT,
            lingua TEXT,
            daltonia TEXT,
            contrasto INTEGER,
            dimensioneTesto REAL DEFAULT 1.2
          )
        ''');
      },
    );
  }

  static Future<int> aggiungiAttivita(Map<String, dynamic> dati) async {
    final db = await apriDatabase();

    return await db.insert('attivita', dati);
  }

  static Future<int> rimuoviAttivita(Map<String, dynamic> dati) async {
    final db = await apriDatabase();

    return await db.delete(
      'attivita',
      where: 'id = ?',
      whereArgs: [dati['id']],
    );
  }

  static Future<int> aggiornaAttivita(int id, Map<String, dynamic> dati) async {
    final db = await apriDatabase();

    return await db.update('attivita', dati, where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Map<String, dynamic>>> leggiAttivita() async {
    final db = await apriDatabase();

    await verificaSQLite();

    return await db.query('attivita');
  }

  //IMPOSTAZIONI
  static Future<int> salvaImpostazioni(Map<String, dynamic> dati) async {
    final db = await apriDatabase();

    return await db.insert('impostazioni', {
      ...dati,
      'id': 1,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }

  static Future<List<Map<String, dynamic>>> leggiImpostazioni() async {
    final db = await apriDatabase();

    return await db.query('impostazioni');
  }

  static Future<int> aggiornaImpostazioni(Map<String, dynamic> dati) async {
    final db = await apriDatabase();

    return await db.update(
      'impostazioni',
      dati,
      where: 'id = ?',
      whereArgs: [1],
    );
  }

  static Future<void> stampaImpostazioni() async {
    final db = await apriDatabase();

    final dati = await db.query('impostazioni');
  }

  static Future<void> verificaSQLite() async {
    final db = await apriDatabase();

    final risultato = await db.rawQuery('SELECT sqlite_version()');
  }
}
