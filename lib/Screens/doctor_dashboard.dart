import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../app_colors.dart';
import 'Pages/chat_screen.dart';

class DoctorDashboardPage extends StatefulWidget {
  const DoctorDashboardPage({Key? key}) : super(key: key);

  @override
  State<DoctorDashboardPage> createState() => _DoctorDashboardPageState();
}

class _DoctorDashboardPageState extends State<DoctorDashboardPage> {
  // These variables are fine
  late final String doctorId;
  late final Future<DocumentSnapshot> _doctorProfileFuture;
  late final Stream<QuerySnapshot> _chatsStream;

  @override
  void initState() {
    super.initState();

    // Get the current doctor's UID
    doctorId = FirebaseAuth.instance.currentUser!.uid;
    print('Current Doctor ID: $doctorId');

    // This fetches the doctor's own profile, which is allowed by the rules
    _doctorProfileFuture = FirebaseFirestore.instance
        .collection('users')
        .doc(doctorId)
        .get();

    // --- CHANGED: THIS IS THE CRUCIAL FIX ---
    // We now use a .where() clause to only get chats where the doctor is a participant.
    // This query matches your security rules and will be allowed.
    _chatsStream = FirebaseFirestore.instance
        .collection('chats')
        .where('participants', arrayContains: doctorId)
        .snapshots();
  }

  @override
  Widget build(BuildContext context) {
    // The FutureBuilder for the profile is mostly fine, so we'll leave it
    return FutureBuilder<DocumentSnapshot>(
      future: _doctorProfileFuture,
      builder: (context, snapProfile) {
        // ... (your existing loading and error handling code for the profile)
        if (snapProfile.connectionState != ConnectionState.done) {
          return Scaffold(
            backgroundColor: AppColors.bgPrimary,
            body: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGolden),
              ),
            ),
          );
        }
        if (!snapProfile.hasData || snapProfile.data!.data() == null) {
          // This also handles the case where the user document might not have a displayName
          return Scaffold(
            backgroundColor: AppColors.bgPrimary,
            body: Center(
              child: Text(
                'Profile not found for ID: $doctorId',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontFamily: 'Inter',
                ),
              ),
            ),
          );
        }
        final profileData = snapProfile.data!.data() as Map<String, dynamic>;
        final doctorName = profileData['displayName'] as String? ?? 'Doctor';

        // --- The rest of your UI code starts here ---
        return Scaffold(
          backgroundColor: AppColors.bgPrimary,
          body: Column(
            children: [
              // Your custom header is fine, no changes needed here
              Container(
                width: double.infinity,
                padding: EdgeInsets.only(
                  top: MediaQuery.of(context).padding.top + 16,
                  left: 20,
                  right: 20,
                  bottom: 24,
                ),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppColors.headerGradientStart,
                      AppColors.headerGradientMid,
                      AppColors.headerGradientEnd,
                    ],
                  ),
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(30),
                    bottomRight: Radius.circular(30),
                  ),
                ),
                child: SafeArea(
                  top: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Top row - Profile icon (left) and Logout (right)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              LucideIcons.stethoscope,
                              color: AppColors.headerText,
                              size: 20,
                            ),
                          ),
                          // Logout button
                          GestureDetector(
                            onTap: () async {
                              // Show confirmation dialog
                              bool? shouldLogout = await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  backgroundColor: AppColors.cardBackgroundWhite,
                                  title: Text(
                                    'Sign Out',
                                    style: TextStyle(
                                      color: AppColors.textPrimary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  content: Text(
                                    'Are you sure you want to sign out?',
                                    style: TextStyle(color: AppColors.textSecondary),
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(16),
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () => Navigator.of(context).pop(false),
                                      child: Text(
                                        'Cancel',
                                        style: TextStyle(color: AppColors.textSecondary),
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () => Navigator.of(context).pop(true),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primaryGolden,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                      ),
                                      child: Text(
                                        'Sign Out',
                                        style: TextStyle(color: Colors.white),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                              // If user confirmed, sign out
                              if (shouldLogout == true) {
                                await FirebaseAuth.instance.signOut();
                                Navigator.of(context).popUntil((route) => route.isFirst);
                              }
                            },
                            child: Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                LucideIcons.logOut,
                                color: AppColors.headerText,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      // Bottom row - Large doctor icon + Title and tagline
                      Row(
                        children: [
                          // Large circular doctor icon
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.25),
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                            child: const Center(
                              child: Text(
                                '👩‍⚕️',
                                style: TextStyle(fontSize: 24),
                              ),
                            ),
                          ),
                          const SizedBox(width: 16),
                          // Title and tagline
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Welcome, $doctorName',
                                  style: TextStyle(
                                    color: AppColors.headerText,
                                    fontSize: 24,
                                    fontWeight: FontWeight.w700,
                                    fontFamily: 'Inter',
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  "Here are your active chats",
                                  style: TextStyle(
                                    color: AppColors.headerText.withOpacity(0.9),
                                    fontSize: 13,
                                    fontFamily: 'Inter',
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              // Content
              Expanded(
                child: StreamBuilder<QuerySnapshot>(
                  stream: _chatsStream,
                  builder: (context, snapChats) {
                    if (snapChats.hasError) {
                      return Center(child: Text('Error: ${snapChats.error}'));
                    }
                    if (snapChats.connectionState == ConnectionState.waiting) {
                      return Center(
                        child: CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(AppColors.primaryGolden),
                        ),
                      );
                    }
                    if (!snapChats.hasData || snapChats.data!.docs.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                color: AppColors.accentSage.withOpacity(0.3),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                LucideIcons.messageCircle,
                                color: AppColors.sageGreen,
                                size: 40,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No chats available',
                              style: TextStyle(
                                color: AppColors.textPrimary,
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                fontFamily: 'Inter',
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Your chats with patients will appear here.',
                              style: TextStyle(
                                color: AppColors.textSecondary,
                                fontSize: 14,
                                fontFamily: 'Inter',
                              ),
                            ),
                          ],
                        ),
                      );
                    }

                    final chatDocs = snapChats.data!.docs;

                    return Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Chats (${chatDocs.length})',
                            style: TextStyle(
                              color: AppColors.textPrimary,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              fontFamily: 'Inter',
                            ),
                          ),
                          const SizedBox(height: 16),
                          Expanded(
                            child: ListView.builder(
                              itemCount: chatDocs.length,
                              itemBuilder: (context, index) {
                                final chatDoc = chatDocs[index];
                                final chatData = chatDoc.data() as Map<String, dynamic>;
                                final List<dynamic> participants = chatData['participants'];

                                // --- CHANGED: SMARTER LOGIC TO FIND THE OTHER USER ---
                                // Find the other user's ID by removing the doctor's ID from the list
                                final otherUserId = participants.firstWhere(
                                      (id) => id != doctorId,
                                  orElse: () => 'Unknown User',
                                );

                                return FutureBuilder<DocumentSnapshot>(
                                  // Fetch the profile of the other user to get their name
                                  future: FirebaseFirestore.instance.collection('users').doc(otherUserId).get(),
                                  builder: (context, snapUser) {

                                    // Default name while loading or if user not found
                                    String otherUserName = 'Loading...';
                                    if(snapUser.connectionState == ConnectionState.done) {
                                      if (snapUser.hasData && snapUser.data!.exists) {
                                        final userData = snapUser.data!.data() as Map<String, dynamic>;
                                        otherUserName = userData['displayName'] ?? 'Patient';
                                      } else {
                                        otherUserName = 'Unknown Patient';
                                      }
                                    }

                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      decoration: BoxDecoration(
                                        color: AppColors.cardBackgroundWhite,
                                        borderRadius: BorderRadius.circular(16),
                                        border: Border.all(color: AppColors.cardBorder, width: 1),
                                        boxShadow: [
                                          BoxShadow(
                                            color: AppColors.primaryGolden.withOpacity(0.1),
                                            blurRadius: 6,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      child: ListTile(
                                        contentPadding: const EdgeInsets.all(16),
                                        leading: Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                            color: AppColors.accentSage.withOpacity(0.3),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            LucideIcons.user, // Changed icon
                                            color: AppColors.sageGreen,
                                            size: 20,
                                          ),
                                        ),
                                        title: Text(
                                          otherUserName, // Display the other user's name
                                          style: TextStyle(
                                            color: AppColors.textPrimary,
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: 'Inter',
                                          ),
                                        ),
                                        subtitle: Text(
                                          'Tap to view conversation',
                                          style: TextStyle(
                                            color: AppColors.textSecondary,
                                            fontSize: 14,
                                            fontFamily: 'Inter',
                                          ),
                                        ),
                                        trailing: Container(
                                          width: 35,
                                          height: 35,
                                          decoration: BoxDecoration(
                                            color: AppColors.primaryGolden.withOpacity(0.1),
                                            shape: BoxShape.circle,
                                          ),
                                          child: Icon(
                                            LucideIcons.messageCircle,
                                            color: AppColors.primaryGolden,
                                            size: 18,
                                          ),
                                        ),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => ChatScreen(
                                                chatId: chatDoc.id,
                                                otherUserName: otherUserName,
                                                otherUserAvatarUrl: '',
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    );
                                  },
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
