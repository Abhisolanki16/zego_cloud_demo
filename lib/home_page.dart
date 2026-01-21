import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:zego_cloud_demo/constant.dart';
import 'package:zego_cloud_demo/notification_service.dart';
import 'package:zego_uikit/zego_uikit.dart';
import 'package:zego_uikit_prebuilt_call/zego_uikit_prebuilt_call.dart';
import 'package:zego_uikit_signaling_plugin/zego_uikit_signaling_plugin.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController userController = TextEditingController(
    text: "user_001",
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Login")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextField(
              controller: userController,
              decoration: const InputDecoration(
                labelText: "Enter User ID (e.g. user_001 or user_002)",
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                final userID = userController.text.trim();
                if (userID.isNotEmpty) {
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => HomePage(userID: userID),
                    ),
                  );
                }
              },
              child: const Text("Continue"),
            ),
          ],
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  final String userID;
  const HomePage({super.key, required this.userID});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String? _fcmToken;

  @override
  void initState() {
    super.initState();
    initZegoService();
  }

  Future<void> initZegoService() async {
    // ✅ Initialize invitation service ONCE per user login
    await ZegoUIKitPrebuiltCallInvitationService().init(
      appID: APP_ID, // 👉 Replace with your actual App ID
      appSign: APP_SIGN, // 👉 Replace with your actual App Sign
      userID: widget.userID,

      userName: widget.userID,
      plugins: [ZegoUIKitSignalingPlugin()],
    );
    await ZegoUIKitPrebuiltCallInvitationService().useSystemCallingUI([
      ZegoUIKitSignalingPlugin(),
    ]);

    // 4) Init FCM and get token (so your server can use it if needed)
    final messaging = FirebaseMessaging.instance;

    // Get device token
    final token = await messaging.getToken();
    _fcmToken = token;
    debugPrint("FCM token: $token");

    print("✅ Zego Call Invitation Service initialized for ${widget.userID}");
  }

  @override
  Widget build(BuildContext context) {
    final targetUser = widget.userID == "user_001" ? "user_002" : "user_001";

    return Scaffold(
      appBar: AppBar(title: Text("Logged in as ${widget.userID}")),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Call $targetUser"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                // <-- define the invitee variable here
                final invitee = ZegoCallUser(targetUser, targetUser);

                try {
                  // returns bool: true = success, false = failed
                  final success = await ZegoUIKitPrebuiltCallInvitationService()
                      .send(
                        invitees: [invitee],
                        isVideoCall: false,
                        resourceID:
                            "zego_voice_call", // must match on receiver side
                      );

                  if (success) {
                    print("📞 Invitation sent to ${invitee.id}");
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("Invitation sent to ${invitee.id}"),
                      ),
                    );
                  } else {
                    print("❌ Failed to send invitation");
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text("Failed to send invitation"),
                      ),
                    );
                  }
                } catch (e) {
                  print("⚠️ Exception while sending invitation: $e");
                  ScaffoldMessenger.of(
                    context,
                  ).showSnackBar(SnackBar(content: Text("Error: $e")));
                }
              },
              child: const Text("Start Voice Call"),
            ),
          ],
        ),
      ),
    );
  }
}
