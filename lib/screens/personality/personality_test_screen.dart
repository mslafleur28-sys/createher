import "package:createher/data/personality_questions.dart";
import "package:createher/screens/profile/profile_summary_screen.dart";
import "package:createher/state/profile_session.dart";
import "package:flutter/material.dart";

class PersonalityTestScreen extends StatefulWidget {
  const PersonalityTestScreen({super.key});

  static const routeName = "/personality";

  @override
  State<PersonalityTestScreen> createState() => _PersonalityTestScreenState();
}

class _PersonalityTestScreenState extends State<PersonalityTestScreen> {
  final Map<String, double> _answers = {};
  late final PageController _page = PageController();

  @override
  void initState() {
    super.initState();
    for (final q in PersonalityQuestions.all) {
      _answers[q.id] = 0.5;
    }
  }

  @override
  void dispose() {
    _page.dispose();
    super.dispose();
  }

  void _finish() {
    final personality =
        PersonalityQuestions.buildProfile(_answers);
    final p = ProfileSession.instance.profile;
    ProfileSession.instance.profile = p.copyWith(personality: personality);
    Navigator.of(context).pushNamedAndRemoveUntil(
      ProfileSummaryScreen.routeName,
      (route) => route.isFirst,
    );
  }

  @override
  Widget build(BuildContext context) {
    final questions = PersonalityQuestions.all;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Her personality"),
        actions: [
          TextButton(
            onPressed: _finish,
            child: const Text("Finish"),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 4),
            child: Row(
              children: [
                Expanded(
                  child: LinearProgressIndicator(
                    value: (_answeredCount) / questions.length,
                  ),
                ),
                const SizedBox(width: 12),
                Text("${_answeredCount}/${questions.length}"),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _page,
              itemCount: questions.length,
              itemBuilder: (context, i) {
                final q = questions[i];
                final value = _answers[q.id] ?? 0.5;
                return Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Question ${i + 1} of ${questions.length}",
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurface
                                  .withValues(alpha: 0.6),
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        q.prompt,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 24),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              q.lowLabel,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                          Text(value.toStringAsFixed(2)),
                          Expanded(
                            child: Text(
                              q.highLabel,
                              textAlign: TextAlign.end,
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: value,
                        onChanged: (v) {
                          setState(() => _answers[q.id] = v);
                        },
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          if (i > 0)
                            OutlinedButton(
                              onPressed: () {
                                _page.previousPage(
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOut,
                                );
                              },
                              child: const Text("Back"),
                            ),
                          const Spacer(),
                          FilledButton(
                            onPressed: i < questions.length - 1
                                ? () {
                                    _page.nextPage(
                                      duration:
                                          const Duration(milliseconds: 250),
                                      curve: Curves.easeOut,
                                    );
                                  }
                                : _finish,
                            child: Text(
                              i < questions.length - 1 ? "Next" : "See profile",
                            ),
                          ),
                        ],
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
  }

  int get _answeredCount => _answers.length;
}
