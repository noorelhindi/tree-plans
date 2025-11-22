// lib/main.dart

import 'package:flutter/material.dart';

// 1. 🌟 استيراد ملف الشجرة الجديدة cistree.dart 🌟
// يجب أن يكون اسم المشروع هنا هو اسم مشروعك الفعلي (مثل flutter_application_1)
import 'package:flutter_application_1/cstree.dart';
import 'package:flutter_application_1/se.dart'; 
import 'package:flutter_application_1/cyber.dart'; 
import 'package:flutter_application_1/cis.dart'; 

void main() {
 runApp(const MyApp());
}
//se
class MyApp extends StatelessWidget {
 const MyApp({super.key});

 @override
 Widget build(BuildContext context) {
 return MaterialApp(
 // يمكنك تغيير العنوان ليناسب التخصص الجديد
 title: 'cs Tree App', 
debugShowCheckedModeBanner: false, 
 theme: ThemeData(
 primarySwatch: Colors.teal, 
 ),
 home: const SeTreePage(), 
 );
 }
}

///////////////////

//cs
// class MyApp extends StatelessWidget {
//  const MyApp({super.key});

//  @override
//  Widget build(BuildContext context) {
//  return MaterialApp(
//  // يمكنك تغيير العنوان ليناسب التخصص الجديد
//  title: 'cs Tree App', 
// debugShowCheckedModeBanner: false, 
//  theme: ThemeData(
//  primarySwatch: Colors.teal, 
//  ),
//  // 2. 🌟 استبدال الكلاس القديم (CSTreePage) بالكلاس الجديد (CisTreePage) 🌟
//  home: const CSTreePage(), 
//  );
//  }
// }



////////////////////////////////

// cis
// class MyApp extends StatelessWidget {
//  const MyApp({super.key});

//  @override
//  Widget build(BuildContext context) {
//  return MaterialApp(

//  title: 'cis Tree App', 
// debugShowCheckedModeBanner: false, 
//  theme: ThemeData(
//  primarySwatch: Colors.teal, 
//  ),

//  home: const CisTreePage(), 
//  );
//  }
// }


// cyber
// class MyApp extends StatelessWidget {
//  const MyApp({super.key});

//  @override
//  Widget build(BuildContext context) {
//  return MaterialApp(
//  // يمكنك تغيير العنوان ليناسب التخصص الجديد
//  title: 'Cyber Tree App', 
// debugShowCheckedModeBanner: false, 
//  theme: ThemeData(
//  primarySwatch: Colors.teal, 
//  ),
//  home: const CyberTreePage(), 
//  );
//  }}


