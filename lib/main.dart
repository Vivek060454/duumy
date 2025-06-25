import 'package:dummy/view/home.dart';
import 'package:flutter/material.dart';
const String projectId = '684fc951003d37a6030f';
const String databaseId = '684fcad90030e810fd60';
const String collectionId = '684fcb360035c855138c';
const String bucketId = '684fdc0a00114ebbfb31';
const String endpoint = 'https://cloud.appwrite.io/v1'; // or your self-hosted URL

void main() {
  runApp(const MaterialApp(
    debugShowCheckedModeBanner: false,
    home: HomePage(),
  ));
}
