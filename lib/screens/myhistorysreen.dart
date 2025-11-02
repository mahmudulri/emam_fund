import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import '../widgets/colors.dart';

class MyHistoryScreen extends StatefulWidget {
  const MyHistoryScreen({super.key});

  @override
  State<MyHistoryScreen> createState() => _MyHistoryScreenState();
}

class _MyHistoryScreenState extends State<MyHistoryScreen> {
  late String userId;
  List<Map<String, dynamic>> userPayments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    userId = Get.arguments;
    loadMyHistory();
  }

  Future<void> loadMyHistory() async {
    final userDoc =
        await FirebaseFirestore.instance.collection('users').doc(userId).get();

    final data = userDoc.data();
    if (data == null || data['history'] == null) {
      setState(() {
        userPayments = [];
        isLoading = false;
      });
      return;
    }

    final List<dynamic> historyRaw = data['history'];

    final List<Map<String, dynamic>> formatted = historyRaw.map((e) {
      return {
        'month': e['month'],
        'amount': e['amount'],
        'paid_at': (e['paid_at'] as Timestamp).toDate(),
      };
    }).toList();

    setState(() {
      userPayments = formatted;
      isLoading = false;
    });
  }

  /// ✅ মাসের ফরম্যাট যেমন: 2025_01 → জানুয়ারি 2025
  String formatMonthName(String monthId) {
    final parts = monthId.split('_');
    if (parts.length != 2) return monthId;

    final year = parts[0];
    final month = int.tryParse(parts[1]) ?? 1;

    const monthNames = [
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
      'ডিসেম্বর',
    ];

    if (month >= 1 && month <= 12) {
      return '${monthNames[month]} $year';
    } else {
      return monthId;
    }
  }

  /// 🗑️ ডিলিট ফাংশন
  Future<void> deletePayment(Map<String, dynamic> item) async {
    final confirm = await Get.dialog<bool>(
      AlertDialog(
        title: Text("নিশ্চিত?"),
        content: Text("আপনি কি এই পরিশোধ রেকর্ডটি ডিলিট করতে চান?"),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            child: Text("না"),
          ),
          ElevatedButton(
            onPressed: () => Get.back(result: true),
            child: Text("হ্যাঁ"),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => isLoading = true);

    try {
      final userRef =
          FirebaseFirestore.instance.collection('users').doc(userId);
      final userDoc = await userRef.get();
      final data = userDoc.data();

      if (data != null && data['history'] != null) {
        final List<dynamic> history = List.from(data['history']);
        history.removeWhere((h) =>
            h['month'] == item['month'] &&
            (h['paid_at'] as Timestamp).toDate() == item['paid_at']);

        final updatedTotal =
            (data['total_paid'] ?? 0) - (item['amount'] as int);

        // ✅ ইউজারের ডেটা আপডেট
        await userRef.update({
          'history': history,
          'total_paid': updatedTotal < 0 ? 0 : updatedTotal,
        });

        // ✅ contributors থেকে ডকুমেন্ট ডিলিট
        await FirebaseFirestore.instance
            .collection("contributions")
            .doc(item['month']) // যেমনঃ 2025_07
            .collection("contributors")
            .doc(userId)
            .delete();

        // ✅ স্ক্রিন আপডেট
        await loadMyHistory();

        // ✅ ড্যাশবোর্ডে রিফ্রেশের জন্য রেজাল্ট ফেরত পাঠানো
        Get.back(result: true);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("✅ সফলভাবে রেকর্ড ডিলিট হয়েছে")),
        );
      }
    } catch (e) {
      debugPrint("❌ Delete failed: $e");
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ ডিলিট করা যায়নি")),
      );
    }

    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.defaultColor,
      appBar: AppBar(
        title: Text("আমার হিস্ট্রি"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: isLoading
            ? Center(child: CircularProgressIndicator())
            : userPayments.isEmpty
                ? Center(
                    child: Text(
                    "আপনার কোন জমা নেই",
                    style: TextStyle(color: Colors.white),
                  ))
                : ListView.builder(
                    itemCount: userPayments.length,
                    itemBuilder: (context, index) {
                      final item = userPayments[index];
                      final formattedDate = DateFormat('dd MMMM yyyy', 'bn_BD')
                          .format(item['paid_at']);

                      return Card(
                        child: ListTile(
                          leading: Icon(Icons.calendar_today),
                          title: Text("মাস: ${formatMonthName(item['month'])}"),
                          subtitle: Text("তারিখ: $formattedDate"),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                "৳ ${item['amount']}",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () async {
                                  await deletePayment(
                                      item); // ✅ কেবল এটুকু রাখুন
                                },
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
