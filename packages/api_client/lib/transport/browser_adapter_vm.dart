import 'package:dio/dio.dart';

HttpClientAdapter createBrowserAdapter() => HttpClientAdapter();

String defaultBaseUrl() => 'http://localhost:8080/api/v1';

