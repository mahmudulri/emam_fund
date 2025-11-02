import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class AddUserScreen extends StatefulWidget {
  const AddUserScreen({super.key});

  @override
  State<AddUserScreen> createState() => _AddUserScreenState();
}

class _AddUserScreenState extends State<AddUserScreen> {
  final idController = TextEditingController();
  final nameController = TextEditingController();
  final passController = TextEditingController();

  bool isLoading = false;
  bool canCreateUser = false;

  Future<void> addUser() async {
    final userId = idController.text.trim(); // সাধারণত ফোন নম্বর
    final name = nameController.text.trim();
    final pass = passController.text.trim();
    final username = userId; // আমরা username হিসেবে ফোন নাম্বারই ব্যবহার করছি

    if (userId.isEmpty || name.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ সব ঘর পূরণ করুন")),
      );
      return;
    }

    setState(() => isLoading = true);

    final userRef = FirebaseFirestore.instance.collection("users").doc(userId);
    final doc = await userRef.get();

    if (doc.exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ এই ইউজার আইডি ইতোমধ্যে আছে")),
      );
      setState(() => isLoading = false);
      return;
    }

    await userRef.set({
      'name': name,
      'username': username, // ✅ নতুন username ফিল্ড
      'password': pass,
      'total_paid': 0,
      'paid_months': [],
      'history': [],
      'can_create_user': canCreateUser,
    });

    setState(() => isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("✅ নতুন ইউজার সফলভাবে তৈরি হয়েছে")),
    );
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("নতুন ইউজার যোগ করুন")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              keyboardType: TextInputType.phone,
              controller: idController,
              decoration: InputDecoration(
                labelText: "ফোন নাম্বার",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: nameController,
              decoration: InputDecoration(
                labelText: "নাম",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              keyboardType: TextInputType.phone,
              controller: passController,
              obscureText: true,
              decoration: InputDecoration(
                labelText: "পাসওয়ার্ড",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            // Row(
            //   children: [
            //     Checkbox(
            //       value: canCreateUser,
            //       onChanged: (val) {
            //         setState(() => canCreateUser = val ?? false);
            //       },
            //     ),
            //     Text("এই ইউজার নতুন ইউজার অ্যাড করতে পারবে"),
            //   ],
            // ),
            const SizedBox(height: 16),
            isLoading
                ? CircularProgressIndicator()
                : SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: addUser,
                      icon: Icon(Icons.person_add),
                      label: Text("ইউজার অ্যাড করুন"),
                    ),
                  )
          ],
        ),
      ),
    );
  }
}
