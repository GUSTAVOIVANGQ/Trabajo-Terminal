import 'package:flowdiagramapp/widgets/onlinegdb_tab.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

/// Sitio simulado: las pruebas deciden cuándo aparece el editor y cuándo
/// termina de cargar la página.
class _FakeSite extends WebViewPlatform {
  bool editorReady = false;
  final scripts = <String>[];
  late PageEventCallback started;
  late PageEventCallback finished;
  late WebResourceErrorCallback failed;
  late NavigationRequestCallback navigation;

  int get insertions =>
      scripts.where((script) => script.contains('int main()')).length;

  @override
  PlatformWebViewController createPlatformWebViewController(
          PlatformWebViewControllerCreationParams params) =>
      _FakeController(params, this);

  @override
  PlatformNavigationDelegate createPlatformNavigationDelegate(
          PlatformNavigationDelegateCreationParams params) =>
      _FakeDelegate(params, this);

  @override
  PlatformWebViewWidget createPlatformWebViewWidget(
          PlatformWebViewWidgetCreationParams params) =>
      _FakeWidget(params);
}

class _FakeController extends PlatformWebViewController {
  _FakeController(super.params, this.site) : super.implementation();

  final _FakeSite site;

  @override
  Future<void> setJavaScriptMode(JavaScriptMode javaScriptMode) async {}

  @override
  Future<void> setPlatformNavigationDelegate(
      PlatformNavigationDelegate handler) async {}

  @override
  Future<void> loadRequest(LoadRequestParams params) async {}

  @override
  Future<void> runJavaScript(String javaScript) async =>
      site.scripts.add(javaScript);

  @override
  Future<Object> runJavaScriptReturningResult(String javaScript) async =>
      site.editorReady ? 1 : 0;
}

class _FakeDelegate extends PlatformNavigationDelegate {
  _FakeDelegate(super.params, this.site) : super.implementation();

  final _FakeSite site;

  @override
  Future<void> setOnNavigationRequest(
          NavigationRequestCallback onNavigationRequest) async =>
      site.navigation = onNavigationRequest;

  @override
  Future<void> setOnPageStarted(PageEventCallback onPageStarted) async =>
      site.started = onPageStarted;

  @override
  Future<void> setOnPageFinished(PageEventCallback onPageFinished) async =>
      site.finished = onPageFinished;

  @override
  Future<void> setOnWebResourceError(
          WebResourceErrorCallback onWebResourceError) async =>
      site.failed = onWebResourceError;
}

class _FakeWidget extends PlatformWebViewWidget {
  _FakeWidget(super.params) : super.implementation();

  @override
  Widget build(BuildContext context) => const SizedBox.expand();
}

void main() {
  const url = 'https://www.onlinegdb.com/online_c_compiler';
  final loading = find.text('Cargando OnlineGDB…');
  late _FakeSite site;

  setUp(() {
    site = _FakeSite();
    WebViewPlatform.instance = site;
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity'),
        (_) async => 'wifi');
    messenger.setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
        (_) async => null);
  });

  Future<void> open(WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(
      home: Scaffold(
        body: OnlineGdbTab(
          cCode: 'int main() { return 0; }',
          compilationSuccess: true,
        ),
      ),
    ));
    site.started(url);
    await tester.pump();
  }

  Future<void> wait(WidgetTester tester, int seconds) async {
    for (var i = 0; i < seconds * 2; i++) {
      await tester.pump(const Duration(milliseconds: 500));
    }
  }

  testWidgets('muestra el editor aunque la página no termine de cargar',
      (tester) async {
    await open(tester);
    await wait(tester, 5);
    expect(loading, findsOneWidget);
    expect(site.insertions, 0);

    site.editorReady = true;
    await wait(tester, 1);
    expect(loading, findsNothing);
    expect(site.insertions, 1);

    // Si la página termina después, el código no se inserta otra vez.
    site.finished(url);
    await wait(tester, 2);
    expect(loading, findsNothing);
    expect(site.insertions, 1);
  });

  testWidgets('quita el aviso cuando la página termina de cargar',
      (tester) async {
    await open(tester);
    site.finished(url);
    await wait(tester, 1);
    expect(loading, findsNothing);
    expect(site.insertions, 1);
  });

  testWidgets('vuelve a insertar el código si la página se recarga',
      (tester) async {
    site.editorReady = true;
    await open(tester);
    await wait(tester, 1);
    site.started(url);
    await tester.pump();
    expect(loading, findsOneWidget);
    await wait(tester, 1);
    expect(loading, findsNothing);
    expect(site.insertions, 2);
  });

  testWidgets('un error de la página detiene la espera', (tester) async {
    await open(tester);
    site.failed(const WebResourceError(
        errorCode: -8,
        description: 'net::ERR_TIMED_OUT',
        isForMainFrame: true));
    await wait(tester, 2);
    expect(loading, findsNothing);
    expect(find.textContaining('net::ERR_TIMED_OUT'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
    expect(site.insertions, 0);
  });

  testWidgets('no oculta los anuncios del sitio', (tester) async {
    site.editorReady = true;
    await open(tester);
    await wait(tester, 1);

    final scripts = site.scripts.join();
    for (final mark in ['ad_unit', 'ad_wrapper', 'adsbygoogle', 'google_ads']) {
      expect(scripts, isNot(contains(mark)));
    }
  });

  testWidgets('un anuncio tocado no saca al editor de la pestaña',
      (tester) async {
    await open(tester);
    Future<NavigationDecision> go(String to, {bool mainFrame = true}) async =>
        site.navigation(NavigationRequest(url: to, isMainFrame: mainFrame));

    expect(await go(url), NavigationDecision.navigate);
    expect(await go('https://anunciante.example/oferta'),
        NavigationDecision.prevent);
    // Los marcos de los anuncios cargan con normalidad.
    expect(await go('https://anunciante.example/banner', mainFrame: false),
        NavigationDecision.navigate);
  });

  testWidgets('se puede cerrar mientras carga', (tester) async {
    await open(tester);
    await tester.pumpWidget(const SizedBox());
    site.finished(url);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });
}
