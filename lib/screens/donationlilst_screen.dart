import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';

import 'donation_details.dart';

class DonationListScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("🎁 ডোনেশন লিস্ট")),
      body: StreamBuilder(
        stream: FirebaseFirestore.instance.collection("donations").snapshots(),
        builder: (context, snapshot) {
          if (!snapshot.hasData)
            return Center(child: CircularProgressIndicator());

          final docs = snapshot.data!.docs;
          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              return ListTile(
                title: Text(doc['name']),
                onTap: () {
                  final currentUserId = GetStorage().read('user_id');

                  Get.to(
                    () => DonationDetailScreen(
                      donationId: doc.id, // এখানে ছিল ভুলে donation.id
                      donationName:
                          doc['name'], // এখানে ছিল ভুলে donation['name']
                    ),
                    arguments: {
                      'user_id': currentUserId,
                    },
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
