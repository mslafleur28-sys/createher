import "package:createher/app/createher_app.dart";
import "package:createher/services/chat_service.dart";
import "package:flutter/material.dart";
import "package:flutter_test/flutter_test.dart";

void main() {
  testWidgets("App boots", (tester) async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await ChatService.initialize();
    await tester.pumpWidget(const CreateHerApp());
    expect(find.byKey(const Key("splash-wordmark")), findsOneWidget);
  });
}
