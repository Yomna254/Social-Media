// database_helper.dart
import 'package:path/path.dart';
import 'package:social_media/favPosts_model.dart';
import 'package:sqflite/sqflite.dart';

Future<Database> _getDB() async {
  return openDatabase(
    join(await getDatabasesPath(), "FavPost.db"),
    version: 1,
    onCreate: (db, version) async {
      await db.execute('''
        CREATE TABLE fav_posts (
          pid INTEGER PRIMARY KEY AUTOINCREMENT,
          postId TEXT NOT NULL,
          username TEXT NOT NULL
        )
      ''');
    },
  );
}

Future<int> insertPost(FavPost post) async {
  final db = await _getDB();
  return await db.insert('fav_posts', post.toMap());
}

Future<List<FavPost>> getPosts() async {
  final db = await _getDB();
  final List<Map<String, dynamic>> maps = await db.query("fav_posts");
  return List.generate(maps.length, (i) => FavPost.fromMap(maps[i]));
}

Future<int> deletePost(String pid) async {
  final db = await _getDB();
  return await db.delete("fav_posts", where: "pid = ?", whereArgs: [pid]);
}

Future<bool> isPostLiked(String postId, String username) async {
  final db = await _getDB();
  final result = await db.query(
    'fav_posts',
    where: 'postId = ? AND username = ?',
    whereArgs: [postId, username],
  );
  return result.isNotEmpty;
}
