import 'package:cloud_firestore/cloud_firestore.dart';

import '../datasources/user_mock_datasource.dart';
import '../models/user.dart';

abstract class UserRepository {
  Future<List<User>> fetchUsers({
    required int page,
    required int pageSize,
    String searchQuery = '',
  });

  Future<User> addUser(User user);

  Future<int> getTotalCount({String searchQuery = ''});
}

/// In-memory implementation used by unit tests and offline mock mode.
class UserRepositoryImpl implements UserRepository {
  final UserMockDataSource _dataSource;

  UserRepositoryImpl(this._dataSource);

  @override
  Future<List<User>> fetchUsers({
    required int page,
    required int pageSize,
    String searchQuery = '',
  }) {
    return _dataSource.fetchUsers(
      page: page,
      pageSize: pageSize,
      searchQuery: searchQuery,
    );
  }

  @override
  Future<User> addUser(User user) {
    return _dataSource.addUser(user);
  }

  @override
  Future<int> getTotalCount({String searchQuery = ''}) {
    return _dataSource.getTotalCount(searchQuery: searchQuery);
  }
}

/// Cloud Firestore implementation using cursor-based pagination.
class FirestoreUserRepository implements UserRepository {
  static const String _collectionName = 'users';

  final FirebaseFirestore _firestore;
  Future<void>? _seedFuture;

  /// Stores the last document snapshot for each page index so the next page
  /// can start after it using `startAfterDocument`.
  final Map<int, DocumentSnapshot<Map<String, dynamic>>> _pageCursors = {};

  FirestoreUserRepository({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference<Map<String, dynamic>> get _usersRef =>
      _firestore.collection(_collectionName);

  Future<void> _ensureSeeded() {
    _seedFuture ??= _seedIfEmpty();
    return _seedFuture!;
  }

  Future<void> _seedIfEmpty() async {
    final existing = await _usersRef.limit(1).get();
    if (existing.docs.isNotEmpty) return;

    final mockUsers = await UserMockDataSource().fetchUsers(
      page: 0,
      pageSize: 100,
    );

    final batch = _firestore.batch();
    for (final user in mockUsers) {
      final doc = _usersRef.doc(user.id);
      batch.set(doc, _toFirestoreMap(user));
    }
    await batch.commit();
  }

  Map<String, dynamic> _toFirestoreMap(User user) {
    return {
      'name': user.name,
      'nameLower': user.name.toLowerCase(),
      'phone': user.phone,
      'age': user.age,
      'imageUrl': user.imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    };
  }

  User _fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    return User(
      id: doc.id,
      name: (data['name'] ?? '').toString(),
      phone: (data['phone'] ?? '').toString(),
      age: (data['age'] as num?)?.toInt() ?? 0,
      imageUrl: data['imageUrl']?.toString(),
    );
  }

  Future<List<DocumentSnapshot<Map<String, dynamic>>>> _searchDocs(
    String query,
  ) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];

    final nameQuery = _usersRef
        .where('nameLower', isGreaterThanOrEqualTo: q)
        .where('nameLower', isLessThan: '$q\uf8ff')
        .limit(100)
        .get();

    final phoneQuery = _usersRef
        .where('phone', isGreaterThanOrEqualTo: q)
        .where('phone', isLessThan: '$q\uf8ff')
        .limit(100)
        .get();

    final results = await Future.wait([nameQuery, phoneQuery]);

    final merged = <String, DocumentSnapshot<Map<String, dynamic>>>{};
    for (final snap in results) {
      for (final doc in snap.docs) {
        merged[doc.id] = doc;
      }
    }

    final list = merged.values.toList();
    list.sort(
      (a, b) => _fromDoc(a)
          .name
          .toLowerCase()
          .compareTo(_fromDoc(b).name.toLowerCase()),
    );
    return list;
  }

  void _resetPagination() {
    _pageCursors.clear();
  }

  @override
  Future<List<User>> fetchUsers({
    required int page,
    required int pageSize,
    String searchQuery = '',
  }) async {
    await _ensureSeeded();

    final query = searchQuery.trim();
    if (query.isNotEmpty) {
      // Search path uses full scan of matching docs and slices by page.
      final docs = await _searchDocs(query);
      final start = page * pageSize;
      if (start >= docs.length) return [];

      final end = (start + pageSize).clamp(0, docs.length);
      return docs.sublist(start, end).map(_fromDoc).toList();
    }

    // Cursor-based pagination for normal listing.
    Query<Map<String, dynamic>> firestoreQuery =
        _usersRef.orderBy('nameLower').limit(pageSize);

    if (page > 0) {
      final previousCursor = _pageCursors[page - 1];
      if (previousCursor == null) {
        // If cursor missing, fallback to fetching from start.
        firestoreQuery = _usersRef.orderBy('nameLower').limit(pageSize);
      } else {
        firestoreQuery = firestoreQuery.startAfterDocument(previousCursor);
      }
    }

    final snapshot = await firestoreQuery.get();

    if (snapshot.docs.isNotEmpty) {
      _pageCursors[page] = snapshot.docs.last;
    }

    return snapshot.docs.map(_fromDoc).toList();
  }

  @override
  Future<User> addUser(User user) async {
    await _ensureSeeded();

    final docRef =
        user.id.isNotEmpty ? _usersRef.doc(user.id) : _usersRef.doc();
    final toSave = user.copyWith(id: docRef.id);

    await docRef.set(_toFirestoreMap(toSave));
    _resetPagination(); // Ordering may have changed.
    return toSave;
  }

  @override
  Future<int> getTotalCount({String searchQuery = ''}) async {
    await _ensureSeeded();

    final query = searchQuery.trim();
    if (query.isNotEmpty) {
      final docs = await _searchDocs(query);
      return docs.length;
    }

    final countSnapshot = await _usersRef.count().get();
    return countSnapshot.count ?? 0;
  }
}