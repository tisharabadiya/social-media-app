import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class CreatePostScreen extends StatefulWidget {
  const CreatePostScreen({super.key});

  @override
  State<CreatePostScreen> createState() => _CreatePostState();
}

class _CreatePostState extends State<CreatePostScreen> {
  final TextEditingController _post = TextEditingController();
  final TextEditingController _media = TextEditingController();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  String? _imageUrl;
  List<String> _hashtags = [];
  List<String> _taggedUsers = [];

  void _parseMeta(String input) {
    final tags = RegExp(r"#(\w+)").allMatches(input).map((e) => e.group(0)!).toSet().toList();
    final users = RegExp(r"@(\w+)").allMatches(input).map((e) => e.group(0)!).toSet().toList();
    setState(() {
      _hashtags = tags;
      _taggedUsers = users;
    });
  }

  void _previewMedia() {
    final url = _media.text.trim();
    if (url.isEmpty || !(url.startsWith('http://') || url.startsWith('https://'))) {
      _showError("Invalid media URL");
      return;
    }
    setState(() => _imageUrl = url);
  }

  Future<void> _submitPost() async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final user = auth.currentUser;

    final text = _post.text.trim();
    _parseMeta(text);

    if (text.isEmpty && (_imageUrl == null || _imageUrl!.isEmpty)) {
      _showError("Post cannot be empty");
      return;
    }

    try {
      await _firestore.collection('posts').add({
        'text': text,
        'imageUrl': _imageUrl ?? '',
        'authorName': user?.displayName ?? 'Anonymous',
        'authorPhoto': user?.photoURL ?? '',
        'createdAt': FieldValue.serverTimestamp(),
        'likes': {},
        'likesCount': 0,
        'hashtags': _hashtags,
        'taggedUsers': _taggedUsers,
      });

      if (mounted) {
        onPostSuccess();
        Navigator.pop(context);
      }

    } catch (_) {
      _showError("Submission failed");
    }
  }

  void _showError(String message) {
    onPostError(message);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
    }
  }

  void _showSuccess() {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Post created successfully ✅")),
      );
    }
  }

  @override
  void dispose() {
    _post.dispose();
    _media.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Create Post"), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: _post,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: "Write something... #hashtag @tagUser",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 12),

            TextField(
              controller: _media,
              decoration: const InputDecoration(
                hintText: "Enter media URL (image or video)",
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 8),

            Row(
              children: [
                OutlinedButton(onPressed: _previewMedia, child: const Text("Preview Media")),
                const Spacer(),
                ElevatedButton(onPressed: _submitPost, child: const Text("Post")),
              ],
            ),

            const SizedBox(height: 14),

            if (_imageUrl != null)
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text("Media Preview:", style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      _imageUrl!,
                      height: 200,
                      width: double.infinity,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) =>
                      const SizedBox(height: 200, child: Center(child: Icon(Icons.broken_image, size: 80))),
                    ),
                  ),
                  const SizedBox(height: 16)
                ],
              ),

            const Text("Hashtags:", style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              children: _hashtags.map((e) => Padding(
                padding: const EdgeInsets.only(right: 5),
                child: Chip(label: Text(e)),
              )).toList(),
            ),

            const SizedBox(height: 8),

            const Text("Tagged Users:", style: TextStyle(fontWeight: FontWeight.bold)),
            Wrap(
              children: _taggedUsers.map((e) => Padding(
                padding: const EdgeInsets.only(right: 5),
                child: Chip(
                  backgroundColor: Colors.blue.shade100,
                  label: Text(e, style: const TextStyle(color: Colors.blue)),
                ),
              )).toList(),
            ),
          ],
        ),
      ),
    );
  }

  // Optional callbacks if you want to override behavior
  Future<void> onSubmit(String text, String? imageUrl, List<String> hashtags, List<String> taggedUsers) async {}
  VoidCallback? onPostSuccess() { _showSuccess(); return null; }
  void onPostError(String error) { _showError(error); }
}
