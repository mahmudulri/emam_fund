import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

class NewPaymentScreen extends StatefulWidget {
  const NewPaymentScreen({super.key});

  @override
  State<NewPaymentScreen> createState() => _NewPaymentScreenState();
}

class _NewPaymentScreenState extends State<NewPaymentScreen> {
  late String userId;

  int? selectedMonth;
  int selectedYear = DateTime.now().year;
  DateTime selectedDate = DateTime.now();
  final amountController = TextEditingController();

  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    userId = Get.arguments; // ✅ এই userId ব্যবহার করেই সব হবে
  }

  Future<void> submitPayment() async {
    if (selectedMonth == null || amountController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("অনুগ্রহ করে মাস নির্বাচন করুন এবং টাকার পরিমাণ লিখুন।"),
      ));
      return;
    }

    final int? amount = int.tryParse(amountController.text.trim());
    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("টাকার পরিমাণ অবশ্যই একটি ধনাত্মক সংখ্যা হতে হবে।"),
      ));
      return;
    }

    final docId = "${selectedYear}_${selectedMonth.toString().padLeft(2, '0')}";

    final contributorRef = FirebaseFirestore.instance
        .collection('contributions')
        .doc(docId)
        .collection('contributors')
        .doc(userId);

    final userRef = FirebaseFirestore.instance.collection('users').doc(userId);

    setState(() => isLoading = true);

    // 🔍 Check if already paid for this month
    final alreadyPaid = await contributorRef.get();
    if (alreadyPaid.exists) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text("আপনি ইতোমধ্যেই এই মাসের জন্য জমা দিয়েছেন।"),
      ));
      return;
    }

    final historyEntry = {
      'month': docId,
      'amount': amount,
      'paid_at': Timestamp.fromDate(selectedDate),
    };

    // ✅ Step 1: contributions/{month}/contributors/{userId}
    await contributorRef.set({
      'amount': amount,
      'paid_at': Timestamp.fromDate(selectedDate),
    });

    // ✅ Step 2: users/{userId} summary & history update
    await userRef.update({
      'total_paid': FieldValue.increment(amount),
      'paid_months': FieldValue.arrayUnion([docId]),
      'history': FieldValue.arrayUnion([historyEntry]),
    });

    setState(() => isLoading = false);

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text("জমা সফলভাবে সম্পন্ন হয়েছে ✅"),
    ));
    Get.back(result: true);
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2023),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final monthNames = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December'
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text("নতুন জমা"),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("মাস ও সাল নির্বাচন করুন",
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: selectedMonth,
                    decoration: InputDecoration(labelText: "মাস"),
                    hint: Text("মাস নির্বাচন করুন"),
                    items: List.generate(12, (index) {
                      return DropdownMenuItem(
                        value: index + 1,
                        child: Text(monthNames[index + 1]),
                      );
                    }),
                    onChanged: (val) => setState(() => selectedMonth = val),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: selectedYear,
                    decoration: InputDecoration(labelText: "সাল"),
                    items: List.generate(5, (index) {
                      final year = DateTime.now().year - 2 + index;
                      return DropdownMenuItem(
                          value: year, child: Text("$year"));
                    }),
                    onChanged: (val) => setState(() => selectedYear = val!),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: amountController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: "টাকার পরিমাণ (৳)",
                hintText: "যেমনঃ ৫০০",
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Text(
                    "তারিখ: ${DateFormat('dd MMM yyyy').format(selectedDate)}"),
                Spacer(),
                TextButton(
                  onPressed: pickDate,
                  child: Text("তারিখ পরিবর্তন করুন"),
                )
              ],
            ),
            const SizedBox(height: 20),
            isLoading
                ? Center(child: CircularProgressIndicator())
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      icon: Icon(Icons.save),
                      label: Text("জমা দিন"),
                      onPressed: submitPayment,
                    ),
                  )
          ],
        ),
      ),
    );
  }
}
