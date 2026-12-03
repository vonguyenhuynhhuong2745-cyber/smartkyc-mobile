import 'package:dio/dio.dart';
import 'package:dio/browser.dart';

HttpClientAdapter createBrowserAdapter() =>
    BrowserHttpClientAdapter(withCredentials: true);

String defaultBaseUrl() => Uri.base.resolve('/api/v1').toString();

