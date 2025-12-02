import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/auth_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Map<String, dynamic>? _userData;

  Future<void> _load() async {
    final auth = Provider.of<AuthService>(context, listen: false);
    final uid = auth.currentUser!.uid;
    final doc =
        await FirebaseFirestore.instance.collection('users').doc(uid).get();
    setState(() {
      _userData = doc.data();
    });
  }

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    if (_userData == null) return Center(child: CircularProgressIndicator());
    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        children: [
          _userData!['photoUrl'] != ''
              ? CircleAvatar(
                radius: 48,
                backgroundImage: NetworkImage(_userData!['photoUrl']),
              )
              : CircleAvatar(
                radius: 48,
                child: Text((_userData!['username'] ?? 'U')[0]),
              ),
          SizedBox(height: 8),
          Text(
            _userData!['username'] ?? '',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 8),
          Text(_userData!['bio'] ?? ''),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              // TODO: open edit profile screen: change username, bio, upload photo to Storage and update users/{uid}
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Edit profile not implemented in this example.',
                  ),
                ),
              );
            },
            child: Text('Edit profile'),
          ),
        ],
      ),
    );
  }
}
