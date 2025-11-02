import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class MonthlyContributionScreen extends StatelessWidget {
  const MonthlyContributionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("📅 মাসভিত্তিক জমা")),
      body: FutureBuilder(
        future:
            FirebaseFirestore.instance.collectionGroup("contributors").get(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());

          final allDocs = snapshot.data!.docs;

          // 🔹 মাসভিত্তিক গ্রুপিং
          Map<String, List<QueryDocumentSnapshot>> monthlyMap = {};
          for (var doc in allDocs) {
            final parentPath = doc.reference.parent.parent;
            if (parentPath != null) {
              final monthId = parentPath.id;
              if (!monthlyMap.containsKey(monthId)) {
                monthlyMap[monthId] = [];
              }
              monthlyMap[monthId]!.add(doc);
            }
          }

          if (monthlyMap.isEmpty) {
            return Center(child: Text("❌ কোনো মাস পাওয়া যায়নি"));
          }

          final monthKeys = monthlyMap.keys.toList()
            ..sort((a, b) => b.compareTo(a));

          return ListView.builder(
            itemCount: monthKeys.length,
            itemBuilder: (context, index) {
              final monthId = monthKeys[index];
              final docs = monthlyMap[monthId]!;
              final total = docs.fold<int>(
                  0, (sum, e) => sum + (e['amount'] as num).toInt());

              return ListTile(
                title: Text("🗓 ${formatMonthId(monthId)}"),
                trailing: Text("৳ $total"),
                onTap: () => showMonthlyDetails(context, monthId, docs),
              );
            },
          );
        },
      ),
    );
  }

  String formatMonthId(String monthId) {
    final parts = monthId.split('_');
    if (parts.length != 2) return monthId;
    final year = parts[0];
    final month = int.tryParse(parts[1]) ?? 1;
    final monthNames = [
      '',
      'জানুয়ারি',
      'ফেব্রুয়ারি',
      'মার্চ',
      'এপ্রিল',
      'মে',
      'জুন',
      'জুলাই',
      'আগস্ট',
      'সেপ্টেম্বর',
      'অক্টোবর',
      'নভেম্বর',
      'ডিসেম্বর'
    ];
    return "${monthNames[month]} $year";
  }

  void showMonthlyDetails(BuildContext context, String monthId,
      List<QueryDocumentSnapshot> contributors) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text("📋 ${formatMonthId(monthId)} - বিস্তারিত"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: contributors.length,
            itemBuilder: (context, index) {
              final c = contributors[index];
              final uid = c.id; // documentId হলো userId
              final amount = c['amount'] ?? 0;

              return FutureBuilder<DocumentSnapshot>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(uid)
                    .get(),
                builder: (context, snapshot) {
                  String name = "লোড হচ্ছে...";
                  if (snapshot.hasData && snapshot.data!.exists) {
                    name = snapshot.data!['name'] ?? 'নাম নেই';
                  }

                  return ListTile(
                    title: Text(name),
                    trailing: Text("৳ $amount"),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: Text("❌ বন্ধ করুন"))
        ],
      ),
    );
  }
}
