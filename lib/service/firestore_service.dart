import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:jogosfirebase/model/jogo_model.dart';


class FirestoreService {
  CollectionReference get _jogosRef {   //pega o id e salva no usuario certo
    final uid = FirebaseAuth.instance.currentUser!.uid;
    return FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('jogos');
  }

  Future<void> adicionarJogo(Jogo jogo) {
    return _jogosRef.add(jogo.toMap());
  }

  Stream<List<Jogo>> getJogosStream() {  //buscar os jogos pelo stream (firebase)
    return _jogosRef.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        return Jogo.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }).toList();
    });
  }

  Future<void> atualizarJogo(Jogo jogo) {
    return _jogosRef.doc(jogo.id).update(jogo.toMap());
  }

  Future<void> deletarJogo(String id) {
    return _jogosRef.doc(id).delete();
  }
}