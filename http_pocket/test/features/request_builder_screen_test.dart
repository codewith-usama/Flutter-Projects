import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_pocket/core/http/models.dart';
import 'package:http_pocket/core/theme/app_theme.dart';
import 'package:http_pocket/features/request/request_builder_screen.dart';
import 'package:http_pocket/features/workspace/workspace_controller.dart';

void main() {
  testWidgets(
    'renders builder at narrow width and large text without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(720, 1600);
      tester.view.devicePixelRatio = 2;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final state = _state();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            workspaceProvider.overrideWith(() => _TestController(state)),
          ],
          child: MaterialApp(
            theme: AppTheme.light,
            home: MediaQuery(
              data: const MediaQueryData(
                size: Size(360, 800),
                textScaler: TextScaler.linear(1.5),
              ),
              child: Scaffold(
                body: RequestBuilderScreen(
                  workspace: state,
                  onOpenSettings: () {},
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pump();

      expect(find.text('Request builder'), findsOneWidget);
      expect(find.text('Send'), findsOneWidget);
      expect(find.text('Params'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('malformed JSON response remains visible as raw text', (
    tester,
  ) async {
    final state = _state(
      response: const ResponseSnapshot(
        statusCode: 200,
        reasonPhrase: 'OK',
        headers: {
          'content-type': ['application/json'],
        },
        elapsed: Duration(milliseconds: 10),
        receivedBytes: 9,
        body: '{not-json',
        contentType: 'application/json',
        truncated: false,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          workspaceProvider.overrideWith(() => _TestController(state)),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: Scaffold(
            body: RequestBuilderScreen(workspace: state, onOpenSettings: () {}),
          ),
        ),
      ),
    );
    await tester.pump();

    expect(find.text('{not-json'), findsOneWidget);
    expect(find.text('Pretty'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}

WorkspaceState _state({ResponseSnapshot? response}) => WorkspaceState(
  draft: RequestDraft.empty().copyWith(url: 'https://example.com'),
  draftRevision: 0,
  history: const [],
  savedRequests: const [],
  environments: const [],
  settings: const AppSettings(),
  response: response,
);

class _TestController extends WorkspaceController {
  _TestController(this.initial);

  final WorkspaceState initial;

  @override
  Future<WorkspaceState> build() async => initial;
}
