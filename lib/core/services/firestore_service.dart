import 'package:cloud_firestore/cloud_firestore.dart';
import '../exceptions/app_exception.dart';

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // CREATE - Ajouter un document
  Future<void> addDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).set(data);
    } on FirebaseException catch (e) {
      throw FirestoreException.fromCode(e.code);
    } catch (e) {
      throw FirestoreException('Erreur lors de l\'ajout du document.');
    }
  }

  // READ - Obtenir un document
  Future<DocumentSnapshot> getDocument({
    required String collection,
    required String docId,
  }) async {
    try {
      return await _firestore.collection(collection).doc(docId).get();
    } on FirebaseException catch (e) {
      throw FirestoreException.fromCode(e.code);
    } catch (e) {
      throw FirestoreException('Erreur lors de la récupération du document.');
    }
  }

  // READ - Stream d'un document
  Stream<DocumentSnapshot> documentStream({
    required String collection,
    required String docId,
  }) {
    return _firestore.collection(collection).doc(docId).snapshots();
  }

  // READ - Obtenir une collection
  Future<QuerySnapshot> getCollection({
    required String collection,
    Query Function(Query query)? queryBuilder,
    int? limit,
  }) async {
    try {
      Query query = _firestore.collection(collection);
      
      if (queryBuilder != null) {
        query = queryBuilder(query);
      }
      
      if (limit != null) {
        query = query.limit(limit);
      }
      
      return await query.get();
    } on FirebaseException catch (e) {
      throw FirestoreException.fromCode(e.code);
    } catch (e) {
      throw FirestoreException('Erreur lors de la récupération de la collection.');
    }
  }

  // READ - Stream d'une collection
  Stream<QuerySnapshot> collectionStream({
    required String collection,
    Query Function(Query query)? queryBuilder,
    int? limit,
  }) {
    Query query = _firestore.collection(collection);
    
    if (queryBuilder != null) {
      query = queryBuilder(query);
    }
    
    if (limit != null) {
      query = query.limit(limit);
    }
    
    return query.snapshots();
  }

  // UPDATE - Mettre à jour un document
  Future<void> updateDocument({
    required String collection,
    required String docId,
    required Map<String, dynamic> data,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).update(data);
    } on FirebaseException catch (e) {
      throw FirestoreException.fromCode(e.code);
    } catch (e) {
      throw FirestoreException('Erreur lors de la mise à jour du document.');
    }
  }

  // DELETE - Supprimer un document
  Future<void> deleteDocument({
    required String collection,
    required String docId,
  }) async {
    try {
      await _firestore.collection(collection).doc(docId).delete();
    } on FirebaseException catch (e) {
      throw FirestoreException.fromCode(e.code);
    } catch (e) {
      throw FirestoreException('Erreur lors de la suppression du document.');
    }
  }

  // BATCH - Opérations en lot
  Future<void> batchWrite(
    Future<void> Function(WriteBatch batch) operations,
  ) async {
    try {
      final batch = _firestore.batch();
      await operations(batch);
      await batch.commit();
    } on FirebaseException catch (e) {
      throw FirestoreException.fromCode(e.code);
    } catch (e) {
      throw FirestoreException('Erreur lors de l\'opération en lot.');
    }
  }

  // TRANSACTION - Opération transactionnelle
  Future<T> runTransaction<T>(
    Future<T> Function(Transaction transaction) updateFunction,
  ) async {
    try {
      return await _firestore.runTransaction(updateFunction);
    } on FirebaseException catch (e) {
      throw FirestoreException.fromCode(e.code);
    } catch (e) {
      throw FirestoreException('Erreur lors de la transaction.');
    }
  }

  // Pagination - Obtenir la page suivante
  Future<QuerySnapshot> getNextPage({
    required String collection,
    required DocumentSnapshot lastDocument,
    Query Function(Query query)? queryBuilder,
    int limit = 20,
  }) async {
    try {
      Query query = _firestore.collection(collection);
      
      if (queryBuilder != null) {
        query = queryBuilder(query);
      }
      
      query = query.startAfterDocument(lastDocument).limit(limit);
      
      return await query.get();
    } on FirebaseException catch (e) {
      throw FirestoreException.fromCode(e.code);
    } catch (e) {
      throw FirestoreException('Erreur lors de la récupération de la page suivante.');
    }
  }

  // Référence à un document
  DocumentReference docRef(String collection, String docId) {
    return _firestore.collection(collection).doc(docId);
  }

  // Référence à une collection
  CollectionReference collectionRef(String collection) {
    return _firestore.collection(collection);
  }
}