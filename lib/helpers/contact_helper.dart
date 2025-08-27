import 'dart:async';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

const String contactTable = "contactTable";
const String idColumn = "idColumn";
const String nameColumn = "nameColumn";
const String emailColumn = "emailColumn";
const String phoneColumn = "phoneColumn";
const String imgColumn = "imgColumn";

class ContactHelper {
  static final ContactHelper _instance = ContactHelper._internal();

  factory ContactHelper() => _instance;

  ContactHelper._internal();

  Database? _db;

  Future<Database> get db async {
    if (_db != null) {
      return _db!;
    } else {
      _db = await initDb();
      return _db!;
    }
  }

  Future<Database> initDb() async {
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, "contactsnew.db");

    return await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int newerVersion) async {
        await db.execute(
          "CREATE TABLE $contactTable("
              "$idColumn INTEGER PRIMARY KEY, "
              "$nameColumn TEXT, "
              "$emailColumn TEXT, "
              "$phoneColumn TEXT, "
              "$imgColumn TEXT)",
        );
      },
    );
  }

  Future<Contact> saveContact(Contact contact) async {
    final dbContact = await db;
    contact.id = await dbContact.insert(
      contactTable,
      contact.toMap(),
    );
    return contact;
  }

  Future<Contact?> getContact(int id) async {
    final dbContact = await db;
    List<Map<String, dynamic>> maps = await dbContact.query(
      contactTable,
      columns: [idColumn, nameColumn, emailColumn, phoneColumn, imgColumn],
      where: "$idColumn = ?",
      whereArgs: [id],
    );
    if (maps.isNotEmpty) {
      return Contact.fromMap(maps.first);
    }
    return null;
  }

  Future<int> deleteContact(int id) async {
    final dbContact = await db;
    return await dbContact.delete(
      contactTable,
      where: "$idColumn = ?",
      whereArgs: [id],
    );
  }

  Future<int> updateContact(Contact contact) async {
    final dbContact = await db;
    return await dbContact.update(
      contactTable,
      contact.toMap(),
      where: "$idColumn = ?",
      whereArgs: [contact.id],
    );
  }

  Future<List<Contact>> getAllContacts() async {
    final dbContact = await db;
    List<Map<String, dynamic>> listMap =
    await dbContact.rawQuery("SELECT * FROM $contactTable");
    List<Contact> listContact =
    listMap.map((m) => Contact.fromMap(m)).toList();
    return listContact;
  }

  Future<int> getNumber() async {
    final dbContact = await db;
    final result = await dbContact.rawQuery("SELECT COUNT(*) FROM $contactTable");
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future close() async {
    final dbContact = await db;
    await dbContact.close();
  }
}

class Contact {
  int? id;
  String name;
  String email;
  String phone;
  String img;

  Contact({
    this.id,
    this.name = '',
    this.email = '',
    this.phone = '',
    this.img = '',
  });

  factory Contact.fromMap(Map<String, dynamic> map) {
    return Contact(
      id: map[idColumn] as int?,
      name: map[nameColumn] as String? ?? '',
      email: map[emailColumn] as String? ?? '',
      phone: map[phoneColumn] as String? ?? '',
      img: map[imgColumn] as String? ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      nameColumn: name,
      emailColumn: email,
      phoneColumn: phone,
      imgColumn: img,
    };
    if (id != null) {
      map[idColumn] = id;
    }
    return map;
  }

  @override
  String toString() {
    return "Contact(id: $id, name: $name, email: $email, phone: $phone, img: $img)";
  }
}
