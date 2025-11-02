import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final currentPassController = TextEditingController();
  final newPassController = TextEditingController();
  final confirmPassController = TextEditingController();

  bool isLoading = false;
  late String userId;

  @override
  void initState() {
    super.initState();
    userId = Get.arguments['user_id'];
  }

  Future<void> changePassword() async {
    final currentPass = currentPassController.text.trim();
    final newPass = newPassController.text.trim();
    final confirmPass = confirmPassController.text.trim();

    if (currentPass.isEmpty || newPass.isEmpty || confirmPass.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("⚠️ সব ঘর পূরণ করুন")),
      );
      return;
    }

    if (newPass != confirmPass) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ নতুন পাসওয়ার্ড মিলছে না")),
      );
      return;
    }

    setState(() => isLoading = true);

    final userRef = FirebaseFirestore.instance.collection("users").doc(userId);
    final doc = await userRef.get();
    final data = doc.data();

    if (data == null || data['password'] != currentPass) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("❌ বর্তমান পাসওয়ার্ড ভুল")),
      );
      return;
    }

    await userRef.update({'password': newPass});

    setState(() => isLoading = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text("✅ পাসওয়ার্ড সফলভাবে পরিবর্তন হয়েছে")),
    );
    Get.back();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("পাসওয়ার্ড পরিবর্তন")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: currentPassController,
              obscureText: false,
              decoration: InputDecoration(labelText: "বর্তমান পাসওয়ার্ড"),
            ),
            SizedBox(height: 12),
            TextField(
              controller: newPassController,
              obscureText: false,
              decoration: InputDecoration(labelText: "নতুন পাসওয়ার্ড"),
            ),
            SizedBox(height: 12),
            TextField(
              controller: confirmPassController,
              obscureText: false,
              decoration:
                  InputDecoration(labelText: "নতুন পাসওয়ার্ড নিশ্চিত করুন"),
            ),
            SizedBox(height: 20),
            isLoading
                ? CircularProgressIndicator()
                : ElevatedButton.icon(
                    onPressed: changePassword,
                    icon: Icon(Icons.save),
                    label: Text("আপডেট করুন"),
                  ),
          ],
        ),
      ),
    );
  }
}
