// login_screen.dart

import 'package:emam_fund/screens/dashboard.dart';
import 'package:emam_fund/widgets/colors.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:get/get.dart'; // if using GetX for routing
import 'package:get_storage/get_storage.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final usernameController = TextEditingController();
  final passwordController = TextEditingController();

  bool isLoading = false;
  final box = GetStorage();

  Future<void> loginUser() async {
    setState(() => isLoading = true);

    final query = await FirebaseFirestore.instance
        .collection('users')
        .where('username', isEqualTo: usernameController.text.trim())
        .where('password', isEqualTo: passwordController.text.trim())
        .limit(1)
        .get();

    setState(() => isLoading = false);

    if (query.docs.isNotEmpty) {
      final user = query.docs.first;
      final userData = user.data();
      // ✅ user_id সেভ করো
      GetStorage().write('user_id', user.id);
      box.write('saved_phone', usernameController.text.trim());

      // ✅ ড্যাশবোর্ডে পাঠান
      Get.to(() => Dashboard(), arguments: {
        'user_id': user.id,
        'user_data': userData,
      });
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('ইউজারনেম বা পাসওয়ার্ড ভুল')),
      );
    }
  }

  bool isTextEntered = false;
  bool isPasswordVisible = false;
  String? savedPhone;
  @override
  void initState() {
    super.initState();
    savedPhone = box.read('saved_phone');
    if (savedPhone != null) {
      usernameController.text = savedPhone!;
    }
  }

  @override
  Widget build(BuildContext context) {
    var screenHeight = MediaQuery.of(context).size.height;
    var screenWidth = MediaQuery.of(context).size.width;
    return Scaffold(
      // appBar: AppBar(title: Text("Login")),
      body: Padding(
        padding: EdgeInsets.all(35.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          children: [
            SizedBox(height: 100),
            Text(
              "কাদিরপাড়া মাদ্রাসা মসজিদ ইমাম ফান্ড",
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppColors.defaultColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 80),
            Container(
              height: 50,
              width: screenWidth,
              decoration: BoxDecoration(
                border: Border.all(
                  width: 1,
                  color: Colors.grey.shade700,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: TextField(
                  keyboardType: TextInputType.phone,
                  controller: usernameController,
                  decoration: InputDecoration(
                    hintText: "ফোন নাম্বার",
                    border: InputBorder.none,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 20,
            ),
            Container(
              height: 50,
              width: screenWidth,
              decoration: BoxDecoration(
                border: Border.all(
                  width: 1,
                  color: Colors.grey.shade700,
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: TextField(
                  obscureText: !isPasswordVisible,
                  controller: passwordController,
                  decoration: InputDecoration(
                    hintText: "পাসওয়ার্ড",
                    border: InputBorder.none,
                    suffixIcon: IconButton(
                      icon: Icon(
                        isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                        color: Colors.grey,
                      ),
                      onPressed: () {
                        setState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(height: 20),
            isLoading
                ? CircularProgressIndicator()
                : GestureDetector(
                    onTap: loginUser,
                    child: Container(
                      height: 45,
                      width: screenWidth,
                      decoration: BoxDecoration(
                        color: AppColors.defaultColor,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Center(
                        child: Text(
                          "লগ ইন করুন",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                  ),
            // isLoading
            //     ? CircularProgressIndicator()
            //     : ElevatedButton(
            //         onPressed: loginUser,
            //         child: Text("Login"),
            //       ),
          ],
        ),
      ),
    );
  }
}
