import 'package:emam_fund/screens/alluser.dart';
import 'package:emam_fund/screens/donation_details.dart';
import 'package:emam_fund/screens/myhistorysreen.dart';
import 'package:emam_fund/screens/new_payment.dart';
import 'package:emam_fund/widgets/colors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

import 'addnewuser.dart';
import 'changepass.dart';
import 'donationlilst_screen.dart';
import 'montly.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  State<Dashboard> createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  late String userId;
  late Map<String, dynamic> userData;

  int personalTotal = 0;
  int overallTotal = 0;

  final _donationNameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    userId = Get.arguments['user_id'];
    userData = Get.arguments['user_data'];

    loadData();
  }

  Future<void> loadData() async {
    int userSum = 0;
    int fundSum = 0;

    // 🔹 ১. ইউজারের মোট জমা
    final userDoc =
        await FirebaseFirestore.instance.collection('users').doc(userId).get();
    if (userDoc.exists && userDoc.data()!.containsKey('total_paid')) {
      userSum = (userDoc['total_paid'] as num).toInt();
    }

    // 🔹 ২. contributors collectionGroup থেকে ফান্ডের মোট হিসাব
    final snap =
        await FirebaseFirestore.instance.collectionGroup("contributors").get();

    for (var doc in snap.docs) {
      final data = doc.data();
      if (data.containsKey('amount')) {
        fundSum += (data['amount'] as num).toInt();
      }
    }

    setState(() {
      personalTotal = userSum;
      overallTotal = fundSum;
    });

    // ✅ Debug log
    debugPrint("💰 সর্বমোট ফান্ড (calculated): ৳ $fundSum");
    debugPrint("🧍‍♂️ আমি মোট দিয়েছি: ৳ $userSum");
    debugPrint("🔐 ইউজার আইডি: $userId");
  }

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    final name = userData['name'];
    final canCreateUser = userData['can_create_user'] == true; // ✅ অনুমতি চেক

    return Scaffold(
      backgroundColor: AppColors.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppColors.backgroundColor,
        automaticallyImplyLeading: false,
        title: Text("$name"),
        centerTitle: true,
      ),
      body: Padding(
        padding: EdgeInsets.all(16.0),
        child: Column(
          children: [
            Text(
              "কাদিরপাড়া মাদ্রাসা মসজিদ ইমাম ফান্ড",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.defaultColor,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(
              height: 20,
            ),
            Container(
              height: 150,
              width: screenWidth,
              decoration: BoxDecoration(
                color: AppColors.defaultColor,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        "ফান্ডে মোট জমা",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        "৳ $overallTotal",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 25,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  Divider(
                    indent: 50,
                    endIndent: 50,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      Text(
                        "আপনি মোট দিয়েছেন",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        "৳ $personalTotal",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 60),

            SizedBox(
              height: 100,
              width: screenWidth,
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: GestureDetector(
                      onTap: () async {
                        final result = await Get.to(() => MyHistoryScreen(),
                            arguments: userId);
                        if (result == true) {
                          await loadData(); // ✅ তথ্য আপডেট করুন
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.defaultColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            "আমার হিষ্ট্রি",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    flex: 1,
                    child: GestureDetector(
                      onTap: () async {
                        final result = await Get.to(() => NewPaymentScreen(),
                            arguments: userId);
                        if (result == true) {
                          await loadData(); // ✅ নতুন ডাটা জমা দেওয়ার পর আপডেট
                        }
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.defaultColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            "জমা দিন",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),

            SizedBox(
              height: 100,
              width: screenWidth,
              child: Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: GestureDetector(
                      onTap: () {
                        Get.to(
                          () => UserListScreen(),
                        );
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.defaultColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            "প্রত্যেকের হিষ্ট্রি",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    width: 10,
                  ),
                  Expanded(
                    flex: 1,
                    child: GestureDetector(
                      onTap: () {
                        Get.to(() => ChangePasswordScreen(), arguments: {
                          'user_id': userId,
                        });
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.defaultColor,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            "পাসওয়ার্ড পরিবর্তন",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                Get.to(() => MonthlyContributionScreen());
              },
              child: Text("📅 মাসিক জমা দেখুন"),
            ),

            // ElevatedButton.icon(
            //   onPressed: () =>
            //       Get.to(() => MyHistoryScreen(), arguments: userId),
            //   icon: Icon(Icons.history),
            //   label: Text("আমার হিষ্ট্রি"),
            // ),
            // const SizedBox(height: 5),
            // ElevatedButton.icon(
            //   onPressed: () => Get.to(
            //     () => UserListScreen(),
            //   ),
            //   icon: Icon(Icons.history),
            //   label: Text("ইউজার হিষ্ট্রি"),
            // ),
            // const SizedBox(height: 5),
            // ElevatedButton.icon(
            //   onPressed: () async {
            //     final result =
            //         await Get.to(() => NewPaymentScreen(), arguments: userId);
            //     if (result == true) {
            //       await loadData(); // ✅ নতুন ডাটা জমা দেওয়ার পর আপডেট
            //     }
            //   },
            //   icon: Icon(Icons.add),
            //   label: Text("নতুন জমা"),
            // ),
            // const SizedBox(height: 5),
            // ElevatedButton.icon(
            //   onPressed: () {
            //     Get.to(() => ChangePasswordScreen(), arguments: {
            //       'user_id': userId,
            //     });
            //   },
            //   icon: Icon(Icons.lock),
            //   label: Text("পাসওয়ার্ড পরিবর্তন"),
            // ),
            // ElevatedButton(
            //   child: Text("🆕 ডোনেশন তৈরি করুন"),
            //   onPressed: () {
            //     showDialog(
            //       context: context,
            //       builder: (_) => AlertDialog(
            //         title: Text("নতুন ডোনেশন তৈরি করুন"),
            //         content: TextField(
            //           controller: _donationNameController,
            //           decoration:
            //               InputDecoration(hintText: "ডোনেশনের নাম লিখুন"),
            //         ),
            //         actions: [
            //           TextButton(
            //               onPressed: () => Get.back(), child: Text("বাতিল")),
            //           ElevatedButton(
            //             child: Text("সাবমিট"),
            //             onPressed: () async {
            //               final name = _donationNameController.text.trim();
            //               if (name.isEmpty) return;

            //               await FirebaseFirestore.instance
            //                   .collection("donations")
            //                   .add({
            //                 'name': name,
            //                 'created_at': Timestamp.now(),
            //               });

            //               _donationNameController.clear();
            //               Get.back();
            //             },
            //           ),
            //         ],
            //       ),
            //     );
            //   },
            // ),

            // // ✅ কেবল অনুমতি থাকলেই এই বাটনটি দেখাবে
            if (canCreateUser)
              ElevatedButton.icon(
                onPressed: () => Get.to(() => AddUserScreen()),
                icon: Icon(
                  Icons.person_add,
                  color: Colors.white,
                ),
                label: Text(
                  "নতুন ইউজার অ্যাড করুন",
                  style: TextStyle(
                    color: Colors.white,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.defaultColor,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
