import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app_colors.dart';
import '../widget/Support_screen_Widgets/doctors_section.dart';
import '../widget/Support_screen_Widgets/feedback_section.dart';
import '../widget/Support_screen_Widgets/instant_support_card.dart';
import '../widget/Support_screen_Widgets/specialists_section.dart';
import '../widget/Support_screen_Widgets/support_header.dart';
import 'Pages/chatBot_screen.dart';
import 'Pages/chatCall_screen.dart';
import 'Pages/chat_screen.dart';


class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  int selectedRating = 0;
  final TextEditingController feedbackController = TextEditingController();

  final Map<String, String> doctorUIDs = {
    'Dr. Faiza': '3gKFWMsPhpP79pJNZnecNNCPRjf1',
    'Dr. Renuka': 'R5Hb9rB9XDRbC2YyCEhuNAi32lN2',
  };

  @override
  Widget build(BuildContext context) {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: AppColors.headerGradientStart,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      body: Column(
        children: [
          const SupportHeader(),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InstantSupportCard(
                    onChatWithAI: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => AIChatbotScreen()),
                    ),
                    onVoiceCall: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => CallingAgentScreen()),
                    ),
                  ),
                  const SizedBox(height: 24),
                  DoctorsSection(
                    doctorUIDs: doctorUIDs,
                    onDoctorContact: _openChatWithDoctor,
                  ),
                  const SizedBox(height: 24),
                  const SpecialistsSection(),
                  const SizedBox(height: 24),
                  FeedbackSection(
                    selectedRating: selectedRating,
                    feedbackController: feedbackController,
                    onRatingChanged: (rating) => setState(() => selectedRating = rating),
                    onSubmitFeedback: _submitFeedback,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _openChatWithDoctor(String doctorName) async {
    final firebaseUser = FirebaseAuth.instance.currentUser;
    if (firebaseUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please login to chat')),
      );
      return;
    }

    final userID = firebaseUser.uid;
    final doctorID = doctorUIDs[doctorName];

    if (doctorID == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Doctor ID for $doctorName not found')),
      );
      return;
    }

    final ids = [userID, doctorID]..sort();
    final chatId = ids.join('_');

    final chatDocRef = FirebaseFirestore.instance.collection('chats').doc(chatId);
    await chatDocRef.set({
      'participants': ids,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ChatScreen(
          chatId: chatId,
          otherUserName: doctorName,
          otherUserAvatarUrl: '',
        ),
      ),
    );
  }

  void _submitFeedback() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thank you for your feedback!')),
    );
  }

  @override
  void dispose() {
    feedbackController.dispose();
    super.dispose();
  }
}
