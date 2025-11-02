// import 'package:cloud_firestore/cloud_firestore.dart';
// import 'models/phone.dart';

// class PhoneService {
//   final _phones = FirebaseFirestore.instance.collection('phones');

//   Stream<List<Phone>> getPhones() {
//     return _phones.snapshots().map((snapshot) => snapshot.docs
//         .map((doc) => Phone.fromMap(doc.data(), doc.id))
//         .toList());
//   }

//   Future<void> addPhone(Phone phone) async => await _phones.add(phone.toMap());
// }
