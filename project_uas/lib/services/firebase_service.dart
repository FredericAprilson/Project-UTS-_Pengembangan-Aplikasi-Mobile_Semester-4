import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';

class FirebaseService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _productsRef =>
      _firestore.collection('products');

  Future<User?> login(String email, String password) async {
    final credential = await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
    return credential.user;
  }

  Future<User?> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user?.updateDisplayName(name);
    return credential.user;
  }

  Future<void> logout() async {
    await _auth.signOut();
  }

  User? get currentFirebaseUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<void> addProduct(Product product) async {
    await _productsRef.doc(product.id).set(product.toMap());
  }

  Stream<List<Product>> streamProducts() {
    return _productsRef
        .orderBy('id', descending: true)
        .snapshots()
        .map((snap) => snap.docs.map((d) => Product.fromMap(d.data())).toList());
  }

  Future<void> deleteProduct(String id) async {
    await _productsRef.doc(id).delete();
  }
}
