import "package:createher/app/createher_app.dart";
import "package:createher/services/chat_service.dart";
import "package:flutter/material.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ChatService.initialize();
  runApp(const CreateHerApp());
}
