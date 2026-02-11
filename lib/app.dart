import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'core/dio/dio_client_impl.dart';
  
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await DioClientImpl.init();
  runApp(const MyApp());
}