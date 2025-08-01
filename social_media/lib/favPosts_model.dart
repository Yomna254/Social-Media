class FavPost {
  final int? pid;
  final String postId;
  final String username;

  FavPost({this.pid, required this.postId, required this.username});

  Map<String, dynamic> toMap() {
    return {'pid': pid, 'postId': postId, 'username': username};
  }

  factory FavPost.fromMap(Map<String, dynamic> map) {
    return FavPost(
      pid: map['pid'],
      postId: map['postId'],
      username: map['username'],
    );
  }
}
