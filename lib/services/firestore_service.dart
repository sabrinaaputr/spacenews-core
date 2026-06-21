import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/article.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  String? get _uid => _auth.currentUser?.uid;

  CollectionReference get _favoritesRef =>
      _firestore.collection('favorites');

  // Simpan artikel ke favorites, dikaitkan dengan uid user yang login
  Future<void> addFavorite(Article article) async {
    if (_uid == null) return;
    await _favoritesRef.doc('${_uid}_${article.id}').set({
      'uid': _uid,
      'id': article.id,
      'title': article.title,
      'imageUrl': article.imageUrl,
      'newsSite': article.newsSite,
      'summary': article.summary,
      'url': article.url,
      'publishedAt': article.publishedAt,
      'savedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFavorite(int articleId) async {
    if (_uid == null) return;
    await _favoritesRef.doc('${_uid}_$articleId').delete();
  }

  Future<bool> isFavorite(int articleId) async {
    if (_uid == null) return false;
    final doc = await _favoritesRef.doc('${_uid}_$articleId').get();
    return doc.exists;
  }

  // Realtime stream daftar favorite milik user yang sedang login
  Stream<List<Map<String, dynamic>>> getFavoritesStream() {
    if (_uid == null) return const Stream.empty();
    return _favoritesRef
        .where('uid', isEqualTo: _uid)
        .orderBy('savedAt', descending: true)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => doc.data() as Map<String, dynamic>).toList());
  }

  // Profile
  Future<Map<String, dynamic>?> getUserProfile() async {
    if (_uid == null) return null;
    final doc = await _firestore.collection('users').doc(_uid).get();
    return doc.data();
  }

  Stream<DocumentSnapshot> getUserProfileStream() {
    return _firestore.collection('users').doc(_uid).snapshots();
  }
}
