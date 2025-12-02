import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';
import 'package:cached_network_image/cached_network_image.dart';

class FeedScreen extends StatelessWidget {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Stream<QuerySnapshot> _postsStream() {
    // For simplicity: order by newest
    return _firestore
        .collection('posts')
        .orderBy('createdAt', descending: true)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context, listen: false);
    final uid = auth.currentUser!.uid;

    return StreamBuilder<QuerySnapshot>(
      stream: _postsStream(),
      builder: (context, snapshot) {
        if (!snapshot.hasData)
          return Center(child: CircularProgressIndicator());
        final docs = snapshot.data!.docs;
        if (docs.isEmpty) return Center(child: Text('No posts yet.'));

        return ListView.builder(
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final doc = docs[index];
            final data = doc.data() as Map<String, dynamic>;
            final postId = doc.id;
            final text = data['text'] ?? '';
            final imageUrl = data['imageUrl'] as String?;
            final authorName = data['authorName'] ?? '';
            final authorPhoto = data['authorPhoto'] ?? '';
            final likesMap = (data['likes'] ?? {}) as Map<String, dynamic>;
            final likesCount = (data['likesCount'] ?? 0) as int;
            final liked = likesMap.containsKey(uid);

            return Card(
              margin: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ListTile(
                    leading:
                        authorPhoto != ''
                            ? CircleAvatar(
                              backgroundImage: NetworkImage(authorPhoto),
                            )
                            : CircleAvatar(
                              child: Text(
                                authorName.isNotEmpty ? authorName[0] : '?',
                              ),
                            ),
                    title: Text(authorName),
                    subtitle: Text(
                      (data['createdAt'] as Timestamp?)?.toDate().toString() ??
                          '',
                    ),
                  ),
                  if (text.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 12),
                      child: Text(text),
                    ),
                  if (imageUrl != null && imageUrl.isNotEmpty)
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: CachedNetworkImage(
                        imageUrl: imageUrl,
                        placeholder:
                            (_, __) => SizedBox(
                              height: 200,
                              child: Center(child: CircularProgressIndicator()),
                            ),
                        errorWidget:
                            (_, __, ___) => SizedBox(
                              height: 200,
                              child: Center(child: Icon(Icons.error)),
                            ),
                      ),
                    ),
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8.0),
                    child: Row(
                      children: [
                        IconButton(
                          icon: Icon(
                            liked ? Icons.favorite : Icons.favorite_border,
                            color: liked ? Colors.red : null,
                          ),
                          onPressed: () async {
                            final postRef = _firestore
                                .collection('posts')
                                .doc(postId);
                            final batch = _firestore.batch();
                            if (liked) {
                              // remove like
                              batch.update(postRef, {
                                'likesCount': FieldValue.increment(-1),
                                'likes.${uid}': FieldValue.delete(),
                              });
                            } else {
                              batch.update(postRef, {
                                'likesCount': FieldValue.increment(1),
                                'likes.${uid}': true,
                              });
                            }
                            await batch.commit();
                          },
                        ),
                        Text('$likesCount'),
                        SizedBox(width: 12),
                        IconButton(
                          icon: Icon(Icons.comment_outlined),
                          onPressed: () {
                            // optional: open comments screen
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
