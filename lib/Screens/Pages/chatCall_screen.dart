import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:livekit_client/livekit_client.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:http/http.dart' as http;
import 'package:manosahoyog_flutter/app_colors.dart';

class CallingAgentScreen extends StatefulWidget {
  const CallingAgentScreen({Key? key}) : super(key: key);

  @override
  State<CallingAgentScreen> createState() => _CallingAgentScreenState();
}

class _CallingAgentScreenState extends State<CallingAgentScreen> with TickerProviderStateMixin {
  // LiveKit
  Room? _room;
  bool _isConnected = false;
  bool _isConnecting = false;
  bool _isMuted = false;

  // Chat
  final List<ChatMessage> _messages = [];
  final ScrollController _scrollController = ScrollController();

  // Animations
  late AnimationController _pulseController;
  late AnimationController _waveController;
  late Animation<double> _pulseAnimation;

  // API Configuration - UPDATE YOUR IP HERE
  final String _backendUrl = 'http://192.168.29.235:8000';
  final String _roomName = 'voice-room';

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _requestPermissions();
    _addMessage(
      'System',
      'Welcome to your AI Health Assistant consultation. Tap "Start Consultation" when ready.',
      isSystem: true,
    );
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _waveController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    )..repeat();

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  Future<void> _requestPermissions() async {
    final status = await Permission.microphone.request();
    if (status.isGranted) {
      _addMessage('System', '✓ Microphone access granted', isSystem: true);
    } else {
      _addMessage('Error', 'Microphone permission required for consultation', isSystem: true);
    }
  }

  Future<Map<String, String>?> _getLiveKitToken() async {
    try {
      _addMessage('System', 'Connecting to your AI doctor...', isSystem: true);

      final participantName = 'patient-${DateTime.now().millisecondsSinceEpoch}';

      final response = await http.post(
        Uri.parse('$_backendUrl/get-token'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'room_name': _roomName,
          'participant_name': participantName,
        }),
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw TimeoutException('Connection timeout');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          'url': data['url'],
          'token': data['token'],
        };
      } else {
        _addMessage('Error', 'Server error: ${response.statusCode}', isSystem: true);
        return null;
      }
    } catch (e) {
      _addMessage('Error', 'Connection failed: $e', isSystem: true);
      return null;
    }
  }

  Future<void> _connectToLiveKit() async {
    if (_isConnecting) return;

    setState(() => _isConnecting = true);

    try {
      final credentials = await _getLiveKitToken();
      if (credentials == null) {
        setState(() => _isConnecting = false);
        return;
      }

      _room = Room();
      _room!.addListener(_onRoomUpdate);

      _room!.createListener().on<RoomEvent>((event) {
        if (event is RoomConnectedEvent) {
          _addMessage('System', '✓ Consultation room ready', isSystem: true);
        } else if (event is TrackSubscribedEvent) {
          if (event.track is RemoteAudioTrack) {
            (event.track as RemoteAudioTrack).start();
          }
        } else if (event is ParticipantConnectedEvent) {
          _addMessage('System', '✓ AI Doctor has joined', isSystem: true);
        }
      });

      await _room!.connect(
        credentials['url']!,
        credentials['token']!,
        connectOptions: ConnectOptions(
          autoSubscribe: true,
        ),
        roomOptions: RoomOptions(
          defaultAudioCaptureOptions: AudioCaptureOptions(
            echoCancellation: true,
            noiseSuppression: true,
            autoGainControl: true,
          ),
        ),
      );

      await _room!.localParticipant?.setMicrophoneEnabled(true);

      setState(() {
        _isConnected = true;
        _isConnecting = false;
      });

      _addMessage('AI Doctor', 'Hello! I\'m your AI health assistant. How are you feeling today? Please describe any concerns you have.');

    } catch (e) {
      setState(() => _isConnecting = false);
      _addMessage('Error', 'Connection failed: $e', isSystem: true);
    }
  }

  void _onRoomUpdate() {
    setState(() {});
  }

  Future<void> _toggleMicrophone() async {
    if (_room?.localParticipant != null) {
      final newState = !_isMuted;
      await _room!.localParticipant!.setMicrophoneEnabled(!newState);
      setState(() => _isMuted = newState);

      _addMessage(
        'System',
        _isMuted ? 'Microphone muted' : 'Microphone active',
        isSystem: true,
      );
    }
  }

  Future<void> _disconnect() async {
    if (_room != null) {
      await _room!.disconnect();
      _room!.removeListener(_onRoomUpdate);
      await _room!.dispose();
      _room = null;
    }

    setState(() {
      _isConnected = false;
      _isMuted = false;
    });

    _addMessage('System', 'Consultation ended. Take care!', isSystem: true);
  }

  void _addMessage(String sender, String text, {bool isSystem = false}) {
    setState(() {
      _messages.add(ChatMessage(
        sender: sender,
        text: text,
        timestamp: DateTime.now(),
        isSystem: isSystem,
      ));
    });

    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _disconnect();
    _scrollController.dispose();
    _pulseController.dispose();
    _waveController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgPrimary,
      appBar: AppBar(
        elevation: 0,
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [
                AppColors.headerGradientStart,
                AppColors.headerGradientMid,
                AppColors.headerGradientEnd,
              ],
            ),
          ),
        ),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.health_and_safety, size: 24),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'AI Health Assistant',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.headerText,
                  ),
                ),
                Text(
                  'Virtual Consultation',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.headerText,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          if (_isConnected)
            Container(
              margin: const EdgeInsets.only(right: 12),
              child: IconButton(
                icon: const Icon(Icons.call_end),
                onPressed: _disconnect,
                tooltip: 'End Consultation',
                style: IconButton.styleFrom(
                  backgroundColor: AppColors.callEnding.withOpacity(0.2),
                ),
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Status Card
          Container(
            margin: const EdgeInsets.all(16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundWhite,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.cardBorder),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primaryGolden.withOpacity(0.1),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: Row(
              children: [
                // Animated Status Icon
                if (_isConnected)
                  ScaleTransition(
                    scale: _pulseAnimation,
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.callActive.withOpacity(0.1),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.callActive,
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.mic,
                        color: AppColors.callActive,
                        size: 28,
                      ),
                    ),
                  )
                else if (_isConnecting)
                  const SizedBox(
                    width: 48,
                    height: 48,
                    child: CircularProgressIndicator(
                      strokeWidth: 3,
                      color: AppColors.primaryGolden,
                    ),
                  )
                else
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.accentSage.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.phone_disabled,
                      color: AppColors.textSecondary,
                      size: 28,
                    ),
                  ),

                const SizedBox(width: 16),

                // Status Text
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _isConnecting
                            ? 'Connecting...'
                            : _isConnected
                            ? _isMuted
                            ? 'On Call (Muted)'
                            : 'Active Consultation'
                            : 'Ready to Connect',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isConnected
                            ? 'Doctor is listening...'
                            : 'Start your consultation',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                // Participants Badge
                if (_isConnected && _room != null)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.accentSunset,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.people,
                          size: 16,
                          color: AppColors.textPrimary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          '${_room!.remoteParticipants.length + 1}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // Messages Area
          Expanded(
            child: _messages.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.accentSunset.withOpacity(0.3),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      _isConnected ? Icons.hearing : Icons.medical_services,
                      size: 64,
                      color: AppColors.primaryGolden,
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    _isConnected
                        ? 'Speak freely about\nyour health concerns'
                        : 'Connect to begin your\nconsultation',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 18,
                      color: AppColors.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            )
                : ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return MessageBubble(message: msg);
              },
            ),
          ),

          // Controls
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.cardBackgroundWhite,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -3),
                ),
              ],
            ),
            child: SafeArea(
              child: !_isConnected && !_isConnecting
                  ? _buildConnectButton()
                  : _isConnecting
                  ? _buildConnectingIndicator()
                  : _buildActiveControls(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConnectButton() {
    return Container(
      width: double.infinity,
      height: 60,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            AppColors.headerGradientStart,
            AppColors.headerGradientEnd,
          ],
        ),
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryGolden.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: _connectToLiveKit,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(30),
          ),
        ),
        child: const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.video_call, size: 28, color: Colors.white),
            SizedBox(width: 12),
            Text(
              'Start Consultation',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConnectingIndicator() {
    return const Center(
      child: Column(
        children: [
          CircularProgressIndicator(
            color: AppColors.primaryGolden,
            strokeWidth: 3,
          ),
          SizedBox(height: 12),
          Text(
            'Connecting to doctor...',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveControls() {
    return Row(
      children: [
        Expanded(
          child: _buildControlButton(
            icon: _isMuted ? Icons.mic_off : Icons.mic,
            label: _isMuted ? 'Unmute' : 'Mute',
            color: _isMuted ? AppColors.callMuted : AppColors.callActive,
            onPressed: _toggleMicrophone,
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildControlButton(
            icon: Icons.call_end,
            label: 'End Call',
            color: AppColors.callEnding,
            onPressed: _disconnect,
          ),
        ),
      ],
    );
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: color.withOpacity(0.3), width: 1.5),
      ),
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 24, color: color),
            const SizedBox(width: 8),
            Text(
              label,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Message Model
class ChatMessage {
  final String sender;
  final String text;
  final DateTime timestamp;
  final bool isSystem;

  ChatMessage({
    required this.sender,
    required this.text,
    required this.timestamp,
    this.isSystem = false,
  });
}

// Message Bubble Widget
class MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const MessageBubble({Key? key, required this.message}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final isDoctor = message.sender == 'AI Doctor';
    final isPatient = message.sender == 'You';
    final isSystem = message.isSystem;

    if (isSystem) {
      return Center(
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 8),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: AppColors.accentSunset.withOpacity(0.3),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.cardBorder,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                message.sender == 'Error'
                    ? Icons.error_outline
                    : Icons.info_outline,
                size: 18,
                color: message.sender == 'Error'
                    ? AppColors.callEnding
                    : AppColors.primaryGolden,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  message.text,
                  style: const TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Align(
      alignment: isDoctor ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        child: Column(
          crossAxisAlignment:
          isDoctor ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            // Sender Header
            Padding(
              padding: const EdgeInsets.only(left: 12, right: 12, bottom: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (isDoctor) ...[
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.accentSage.withOpacity(0.3),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.medical_services,
                        size: 14,
                        color: AppColors.sageGreen,
                      ),
                    ),
                    const SizedBox(width: 6),
                  ],
                  Text(
                    isDoctor ? 'AI Doctor' : 'You',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDoctor
                          ? AppColors.sageGreen
                          : AppColors.primaryGolden,
                    ),
                  ),
                  if (isPatient) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: AppColors.accentSunset.withOpacity(0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.person,
                        size: 14,
                        color: AppColors.primaryGolden,
                      ),
                    ),
                  ],
                ],
              ),
            ),

            // Message Content
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDoctor
                    ? AppColors.cardBackgroundWhite
                    : AppColors.accentSunset.withOpacity(0.3),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(20),
                  topRight: const Radius.circular(20),
                  bottomLeft: Radius.circular(isDoctor ? 4 : 20),
                  bottomRight: Radius.circular(isDoctor ? 20 : 4),
                ),
                border: Border.all(
                  color: isDoctor
                      ? AppColors.sageGreen.withOpacity(0.3)
                      : AppColors.primaryGolden.withOpacity(0.3),
                  width: 1.5,
                ),
                boxShadow: [
                  BoxShadow(
                    color: (isDoctor
                        ? AppColors.sageGreen
                        : AppColors.primaryGolden)
                        .withOpacity(0.1),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message.text,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    _formatTime(message.timestamp),
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary.withOpacity(0.6),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatTime(DateTime time) {
    return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
  }
}