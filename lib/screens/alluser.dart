import 'package:emam_fund/widgets/colors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class UserListScreen extends StatefulWidget {
  const UserListScreen({super.key});

  @override
  State<UserListScreen> createState() => _UserListScreenState();
}

class _UserListScreenState extends State<UserListScreen> {
  List<Map<String, dynamic>> userList = [];
  bool isLoading = true;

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
    'ডিসেম্বর',
  ];

  String formatBanglaMonth(String code) {
    final parts = code.split('_');
    if (parts.length != 2) return code;
    final year = parts[0];
    final monthIndex = int.tryParse(parts[1]) ?? 0;
    if (monthIndex < 1 || monthIndex > 12) return code;
    return "${monthNames[monthIndex]} $year";
  }

  @override
  void initState() {
    super.initState();
    fetchUsersWithHistory();
  }

  Future<void> fetchUsersWithHistory() async {
    final snapshot = await FirebaseFirestore.instance.collection("users").get();

    final List<Map<String, dynamic>> tempList = [];

    for (var doc in snapshot.docs) {
      final data = doc.data();

      final name = data['name'] ?? 'অজানা';
      final totalPaid = (data['total_paid'] ?? 0) as int;
      final history = (data['history'] ?? []) as List<dynamic>;

      // মাসভিত্তিক হিসাব বানাও
      Map<String, int> monthWise = {};
      for (var entry in history) {
        final month = entry['month'];
        final amount = (entry['amount'] ?? 0) as int;
        monthWise[month] = amount;
      }

      tempList.add({
        'name': name,
        'total_paid': totalPaid,
        'monthwise': monthWise,
      });
    }

    setState(() {
      userList = tempList;
      isLoading = false;
    });
  }

  bool isNamevisible = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.defaultColor,
      appBar: AppBar(
        title: Row(
          children: [
            Text("ইউজার লিস্ট"),
            Spacer(),
            IconButton(
              icon: Icon(
                isNamevisible ? Icons.visibility : Icons.visibility_off,
                color: Colors.black,
              ),
              onPressed: () {
                setState(() {
                  isNamevisible = !isNamevisible;
                });
              },
            ),
          ],
        ),
      ),
      body: isLoading
          ? Center(child: CircularProgressIndicator())
          : ListView.builder(
              itemCount: userList.length,
              itemBuilder: (context, index) {
                final user = userList[index];
                final monthwise = user['monthwise'] as Map<String, int>;

                return Card(
                  elevation: 2.0,
                  margin: EdgeInsets.all(10),
                  child: Padding(
                    padding: const EdgeInsets.all(12.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              "নাম : ",
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                            Text(
                              isNamevisible ? user['name'] : "********",
                              style: TextStyle(
                                  fontSize: 15, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                        SizedBox(height: 5),
                        Text(
                          "মোট জমা: ৳ ${user['total_paid']}",
                          style: TextStyle(
                            color: Colors.black,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 10),
                        Table(
                          border: TableBorder.all(color: Colors.grey.shade400),
                          columnWidths: const {
                            0: FlexColumnWidth(2),
                            1: FlexColumnWidth(1),
                          },
                          children: [
                            TableRow(
                              decoration:
                                  BoxDecoration(color: Colors.grey[300]),
                              children: const [
                                Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text("মাস",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold)),
                                ),
                                Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text("টাকা",
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                            ...monthwise.entries.map(
                              (entry) => TableRow(children: [
                                Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text(formatBanglaMonth(
                                      entry.key)), // ✅ Updated
                                ),
                                Padding(
                                  padding: EdgeInsets.all(8.0),
                                  child: Text("৳ ${entry.value}"),
                                ),
                              ]),
                            ),
                          ],
                        )
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
