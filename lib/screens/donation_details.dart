import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class DonationDetailScreen extends StatelessWidget {
  final String donationId;
  final String donationName;

  DonationDetailScreen({required this.donationId, required this.donationName});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("ডিটেইলস - $donationName")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance
            .collection("donations")
            .doc(donationId)
            .collection("contributors")
            .orderBy('donated_at', descending: true)
            .snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;
          final total =
              docs.fold<int>(0, (sum, doc) => sum + (doc['amount'] as int));

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(12.0),
                child: Text("মোট ডোনেশন: ৳ $total",
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    columns: const [
                      DataColumn(label: Text('নাম')),
                      DataColumn(label: Text('পরিমাণ (৳)')),
                      DataColumn(label: Text('তারিখ')),
                    ],
                    rows: docs.map((doc) {
                      return DataRow(cells: [
                        DataCell(Text(doc['user_name'])),
                        DataCell(Text("৳ ${doc['amount']}")),
                        DataCell(Text(
                          DateFormat('dd MMM yyyy')
                              .format(doc['donated_at'].toDate()),
                        )),
                      ]);
                    }).toList(),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(8.0),
                child: ElevatedButton(
                  child: Text("➕ ডোনেশন অ্যাড করুন"),
                  onPressed: () => showAddDonationPopup(context),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void showAddDonationPopup(BuildContext context) {
    final _amountController = TextEditingController();

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("নতুন ডোনেশন দিন"),
        content: TextField(
          controller: _amountController,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(labelText: "পরিমাণ (৳)"),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text("বাতিল")),
          ElevatedButton(
            child: Text("সাবমিট"),
            onPressed: () async {
              final amount = int.tryParse(_amountController.text.trim()) ?? 0;
              if (amount <= 0) return;

              // ✅ ইউজার আইডি ও নাম
              final userId = Get.arguments?['user_id']; // Dashboard থেকে পাঠানো
              if (userId == null) return;

              final userSnapshot = await FirebaseFirestore.instance
                  .collection('users')
                  .doc(userId)
                  .get();

              final userName = userSnapshot.data()?['name'] ?? 'Unknown';

              // ✅ সংরক্ষণ
              await FirebaseFirestore.instance
                  .collection("donations")
                  .doc(donationId)
                  .collection("contributors")
                  .add({
                'user_id': userId,
                'user_name': userName,
                'amount': amount,
                'donated_at': Timestamp.now(),
              });

              Get.back();
            },
          ),
        ],
      ),
    );
  }
}
