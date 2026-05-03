import "package:createher/app/createher_app.dart";
import "package:createher/services/chat_service.dart";
import "package:createher/state/profile_session.dart";
import "package:flutter/material.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ProfileSession.hydrateFromDisk();
  await ChatService.initialize();
  runApp(const CreateHerApp());
}
