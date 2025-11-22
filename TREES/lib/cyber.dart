import 'package:flutter/material.dart';


// ----------------------------------------------------
// 0. تعريف الألوان
// ----------------------------------------------------
const Color kDarkGreen = Color(0xFF14532D); 
const Color kHeaderBg = Color(0xFF062223);

// ----------------------------------------------------
// 1. كلاس بيانات المادة والمفتاح (CourseData)
// ----------------------------------------------------
class CourseData {
  final String text;
  final Color color;
  // المفتاح العالمي لتحديد موقع الويدجت (غير ثابت - Non-const)
  final GlobalKey key = GlobalKey(); 
  
  CourseData({required this.text, required this.color});
}

// ----------------------------------------------------
// 2. كلاس مربع المادة (CourseBox)
// ----------------------------------------------------
class CourseBox extends StatelessWidget {
  final CourseData data;
  
  CourseBox({required this.data}) : super(key: data.key);

  @override
  Widget build(BuildContext context) {
    return Container(
      // تم توسيع العرض لاستيعاب النصوص الطويلة
      width: 46, 
      height: 48,
      padding: const EdgeInsets.all(4.0),
      margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 4), // تقليل الهوامش الداخلية هنا
      decoration: BoxDecoration(
        color: data.color, 
        borderRadius: BorderRadius.circular(14.0),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25), 
            blurRadius: 3,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Center( 
        child: Text(
          data.text,
          textAlign: TextAlign.center,
          maxLines: 4,
          style: const TextStyle(
            fontSize: 9, 
            color: Color.fromARGB(255, 0, 0, 0),
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

// ----------------------------------------------------
// 3. كلاس رسام الأسهم (TreePainter) - المُصحح للأسهم المتعامدة
// ----------------------------------------------------
class TreePainter extends CustomPainter {
  final Map<GlobalKey, List<GlobalKey>> connections; 
  final GlobalKey painterKey; 

  TreePainter({required this.connections, required this.painterKey}); 

  // 💡 هذه الدالة هي قلب الرسم المتعامد
  void _drawOrthogonalLine(Canvas canvas, Paint paint, Offset start, Offset end) {
    final Path path = Path();
    path.moveTo(start.dx, start.dy);

    // 1. حساب نقطة الانحناء الرأسية (Mid-Y):
    // نستخدم نقطة المنتصف بين أسفل الأب وأعلى الابن
    final double midY = start.dy + (end.dy - start.dy) / 2;

    // 1. الخط الرأسي الأول (نزول من الأب)
    path.lineTo(start.dx, midY);

    // 2. الخط الأفقي (انتقال لليسار أو اليمين)
    path.lineTo(end.dx, midY);

    // 3. الخط الرأسي الثاني (صعود للوصول إلى الابن)
    path.lineTo(end.dx, end.dy);

    canvas.drawPath(path, paint);
  }

  // 4. دالة لرسم رأس السهم (مُعدّلة للخطوط الرأسية النهائية)
  void _drawArrowhead(Canvas canvas, Paint paint, Offset tip) {
    const double arrowSize = 5.0; 
    
    // رأس السهم الأيسر (x - offset, y - length)
    canvas.drawLine(tip, Offset(tip.dx - arrowSize / 2, tip.dy - arrowSize), paint);
    // رأس السهم الأيمن (x + offset, y - length)
    canvas.drawLine(tip, Offset(tip.dx + arrowSize / 2, tip.dy - arrowSize), paint);
  }


  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = kDarkGreen
      ..strokeWidth = 2.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round; // تحسين شكل نهايات الخطوط
      
    final RenderBox? customPaintBox = painterKey.currentContext?.findRenderObject() as RenderBox?;
    
    if (customPaintBox == null || !customPaintBox.attached) return;
    
    // الإزاحة اللازمة لتحويل الإحداثيات العالمية إلى إحداثيات محلية للرسام
    final Offset globalToLocalOffset = customPaintBox.localToGlobal(Offset.zero);

    connections.forEach((parentKey, childrenKeys) {
      final RenderBox? parentBox = parentKey.currentContext?.findRenderObject() as RenderBox?;
      if (parentBox == null || !parentBox.attached) return;

      // 1. نقطة البداية (منتصف أسفل الأب) - إحداثيات عالمية
      final Offset parentGlobalBottomCenter = parentBox.localToGlobal(parentBox.size.bottomCenter(Offset.zero));
      
      for (var childKey in childrenKeys) {
        final RenderBox? childBox = childKey.currentContext?.findRenderObject() as RenderBox?;
        if (childBox == null || !childBox.attached) continue;

        // 2. نقطة النهاية (منتصف أعلى الابن) - إحداثيات عالمية
        final Offset childGlobalTopCenter = childBox.localToGlobal(childBox.size.topCenter(Offset.zero));
        
        // تحويل النقاط إلى إحداثيات محلية للرسام
        final Offset startPoint = parentGlobalBottomCenter - globalToLocalOffset; 
        final Offset endPoint = childGlobalTopCenter - globalToLocalOffset; 

        // رسم الخط المتعامد
        _drawOrthogonalLine(canvas, paint, startPoint, endPoint);
        
        // رسم رأس السهم
        _drawArrowhead(canvas, paint, endPoint);
      }
    });
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true; 
}


// ----------------------------------------------------
// 4. كلاس الصفحة الرئيسي (CSTreePage) - أصبح StatefulWidget
// ----------------------------------------------------

class CyberTreePage extends StatefulWidget {
const CyberTreePage({super.key});

@override
State<CyberTreePage> createState() => _CSTreePageState();
}

class _CSTreePageState extends State<CyberTreePage> {
  
  final GlobalKey _painterKey = GlobalKey(); 

  // 💡 تعريف جميع المواد كمتغيرات CourseData 
  // --- السنة الأولى (Year 1) - اللون: #41887E ---
  final Color year1Color = const Color(0xFF41887E);
  final CourseData cs1_1 = CourseData(text: 'أساسيات تكنولوجيا المعلومات', color: const Color(0xFF41887E));
  final CourseData cs1_2= CourseData(text: 'متطلب جامعة', color: const Color(0xFF41887E));
  final CourseData cs1_3 = CourseData(text: 'التفاضل والتكامل', color: const Color(0xFF41887E));
  final CourseData cs1_4 = CourseData(text: 'مهارات الحاسوب', color: const Color(0xFF41887E));
  final CourseData cs1_5 = CourseData(text: 'اللغة الانجليزية', color: const Color(0xFF41887E));

  final CourseData cs1_6 = CourseData(text: 'تصميم المنطق الرقمي', color: const Color(0xFF41887E));
  final CourseData cs1_7 = CourseData(text: ' ميادئ تراسل البيانات والشبكات', color: const Color(0xFF41887E));
  final CourseData cs1_8 = CourseData(text: 'احتمالات وإحصاء', color: const Color(0xFF41887E));
  final CourseData cs1_9 = CourseData(text: ' الجبر الخطي', color: const Color(0xFF41887E));
  final CourseData cs1_10 = CourseData(text: ' اساسيات البرمجة', color: const Color(0xFF41887E));
  final CourseData cs1_11 = CourseData(text: ' الكتابة التقنيةومهارات الاتصال ', color: const Color(0xFF41887E));
  
  // --- السنة الثانية (Year 2) - اللون: #4E977A ---
  final Color year2Color = const Color(0xFF4E977A);
  final CourseData cs2_1 = CourseData(text: ' شبكات الحاسوب', color: const Color(0xFF4E977A));
  final CourseData cs2_2 = CourseData(text: ' التحليل العددي ', color: const Color(0xFF4E977A));
  final CourseData cs2_3 = CourseData(text: 'الرياضيات المتقطعة', color: const Color(0xFF4E977A));
  final CourseData cs2_4 = CourseData(text: 'البرمجة الموجهة للكيانات', color: const Color(0xFF4E977A));
  final CourseData cs2_5 = CourseData(text: 'متطلب جامعة', color: const Color(0xFF4E977A));
  final CourseData cs2_6 = CourseData(text:  ' شبكات الحاسوب اللاسلكية', color: const Color(0xFF4E977A));
  
  final CourseData cs2_7 = CourseData(text: '  امن المعلومات', color: const Color(0xFF4E977A));
  final CourseData cs2_8 = CourseData(text: '  مادة حرة', color: const Color(0xFF4E977A));
  final CourseData cs2_9 = CourseData(text: 'تراكيب البيانات', color: const Color(0xFF4E977A));
  final CourseData cs2_10 = CourseData(text: '   تراكيب البيانات والخوازرميات', color: const Color(0xFF4E977A));
  final CourseData cs2_11 = CourseData(text: ' البرمجة المرئية', color: const Color(0xFF4E977A));
  final CourseData cs2_12 = CourseData(text: 'متطلب جامعة', color: const Color(0xFF4E977A));

  

  // --- السنة الثالثة (Year 3) - اللون: #7AB37C ---
  final Color year3Color = const Color(0xFF7AB37C);
  final CourseData cs3_1 = CourseData(text: '   نظرية التشفير', color: const Color(0xFF7AB37C));
  final CourseData cs3_2 = CourseData(text: ' امن الشبكات', color: const Color(0xFF7AB37C));
  final CourseData cs3_3 = CourseData(text: 'نظام تشغيل /لينكس', color: const Color(0xFF7AB37C));
  final CourseData cs3_4 = CourseData(text: ' قواعد البيانات', color: const Color(0xFF7AB37C));
  final CourseData cs3_5 = CourseData(text: 'متطلب جامعة  ', color: const Color(0xFF7AB37C));

  final CourseData cs3_6 = CourseData(text: ' متطلب تخصص اختياري', color: const Color(0xFF7AB37C));
  final CourseData cs3_7 = CourseData(text: ' مراقبة الشبكات وتوثيقها', color: const Color(0xFF7AB37C));
  final CourseData cs3_8 = CourseData(text: '    برتوكولات امن الشبكات والمعلومات', color: const Color(0xFF7AB37C));
  final CourseData cs3_9 = CourseData(text: ' تحليل وتصميم النظم', color: const Color(0xFF7AB37C));
  final CourseData cs3_10 = CourseData(text: ' برمجة تطبيقات الانترنت' ,color: const Color(0xFF7AB37C));
  final CourseData cs3_11 = CourseData(text: 'متطلب جامعة  ', color: const Color(0xFF7AB37C));

  // --- السنة الرابعة (Year 4) - اللون: #EFF293 ---
  final Color year4Color = const Color(0xFFEFF293);
  final CourseData cs4_1 = CourseData(text: 'تحليل مخاطر الشبكات', color: const Color(0xFFEFF293));
  final CourseData cs4_2 = CourseData(text: '   الاختراق الاخلاقي', color: const Color(0xFFEFF293));
  final CourseData cs4_3 = CourseData(text: '  متطلب تخصص اختياري', color: const Color(0xFFEFF293));
  final CourseData cs4_4 = CourseData(text: '  متطلب  جامعة', color: const Color(0xFFEFF293));
  final CourseData cs4_5 = CourseData(text: 'متطلب جامعة', color: const Color(0xFFEFF293));
  
  final CourseData cs4_6 = CourseData(text: 'التدريب الميداني', color: const Color(0xFFEFF293));
  final CourseData cs4_7 = CourseData(text: ' الجرائم الالكترونيةوالادلة الرقمية', color: const Color(0xFFEFF293));
  final CourseData cs4_8 = CourseData(text: '  مشروع تخرج', color: const Color(0xFFEFF293));
  final CourseData cs4_9 = CourseData(text: 'متطلب  جامعة', color: const Color(0xFFEFF293));
  final CourseData cs4_10 = CourseData(text:'متطلب تخصص اختياري', color: const Color(0xFFEFF293));
  

  // 💡 تحديد خريطة العلاقات (المتطلبات المسبقة) - تم توسيعها لتظهر مثالاً أوضح
  late final Map<GlobalKey, List<GlobalKey>> connections;

  @override
  void initState() {
    super.initState();
    // تم إضافة مزيد من الروابط كمثال لترى الأسهم المتعامدة تعمل
    connections = {
      // الأب (المتطلب السابق) : [الابن 1، الابن 2، ...]
      cs1_1.key: [cs1_6.key,cs1_7.key],
      cs1_3.key:[cs1_8.key,cs1_9.key],
      cs1_4.key:[cs1_10.key,cs1_11.key],
      cs1_5.key:[cs1_11.key],
      cs1_7.key:[cs2_1.key],
      cs1_9.key:[cs2_2.key,cs2_3.key],
      cs1_10.key:[cs2_4.key],


      cs2_1.key:[cs2_6.key,cs2_7.key,cs3_3.key],
      cs2_3.key:[cs2_9.key],
      cs2_4.key:[cs2_9.key,cs2_10.key],
      cs2_7.key:[cs3_1.key,cs3_2.key,cs3_8.key],
      cs2_9.key:[cs3_4.key],
      cs2_10.key:[cs3_10.key],

      cs3_2.key:[cs3_7.key,cs4_1.key],
      cs3_4.key:[cs3_9.key,cs3_10.key],
      cs3_7.key:[cs4_2.key,cs4_7.key],
      cs3_8.key:[cs4_2.key],


      

    };

    // تأخير تحديث الصفحة لضمان حساب الإحداثيات بعد بناء الـ Widgets
    WidgetsBinding.instance.addPostFrameCallback((_) {
      setState(() {});
    });
  }

  // 5. دالة بناء الصف
  Widget _buildCourseRow(List<Widget> courses) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start, 
      crossAxisAlignment: CrossAxisAlignment.start,
      children: courses.map((c) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2.0),
        child: c,
      )).toList(),
    );
  }
Widget _buildYearSection(String label, List<Widget> rows) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15.0), 
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. عمود صفوف المواد (الـ Courses)
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: rows.map((row) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 10.0), 
                child: row,
              )).toList(),
            ),
          ),

          // 2. تسمية السنة (نص رأسي عادي على اليمين)
          Container(
            // 💡 top: 40 لوضعها في منتصف الصفوف
            margin: const EdgeInsets.only(left: 10, top: 40), 
            child: RotatedBox( // لتدوير النص رأسياً
              quarterTurns: 1, // تدوير 90 درجة 
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: kDarkGreen, 
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
 // 7. بناء الويدجت الرئيسي (باستخدام Stack)
 @override
Widget build(BuildContext context) {
 return Scaffold(
 backgroundColor: const Color(0xFFF7F4D1),
 body: Stack(
 children: [
 // 1. رسام الأسهم (في الخلفية)
 Positioned.fill(
 child: CustomPaint(
 key: _painterKey, 
 painter: TreePainter(
 connections: connections,
 painterKey: _painterKey, 
 ),
 ),
 ),

 // 2. المحتوى الفعلي (القابل للتمرير)
 SingleChildScrollView(
 child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
 children: <Widget>[
 // --- شريط الهيدر ---
 Container(
height: 120,
 padding: const EdgeInsets.only(top: 40, left: 20, right: 20, bottom: 10),
 color: kHeaderBg,
 child: Row(
 children: <Widget>[ 
 Container(
 padding: const EdgeInsets.all(8.0),
 decoration: BoxDecoration(
 color: const Color(0xFF062223),
 borderRadius: BorderRadius.circular(50),
 border: Border.all(
 color: const Color(0xFF0F6412), 
 width: 3.0,
 ),
 ),
 child: const Icon(Icons.arrow_back, color: Color(0xFF0F6412), size: 24),
 ),

 const SizedBox(width: 20),

const Text(
 'Your Tree',
 textAlign: TextAlign.center,
 style: TextStyle(
 color: Color(0xFFF7F4D1),
 fontSize: 48,
  fontWeight: FontWeight.bold,
 ),
 ),
 ],
 ),
 ),
                // 🌟 محتوى الشجرة الفعلي (المواد)
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // --- السنة الأولى (Year 1) ---
                    
          
          // --- السنة الأولى (Year 1) ---
          _buildYearSection(
            'السنة الأولى',
            [
              // الصف الأول
              _buildCourseRow(
                [ 
                  CourseBox(data: cs1_1), 
                  CourseBox(data: cs1_2),
                  
                  CourseBox(data: cs1_3),
                  const SizedBox(width: 53),
                  CourseBox(data: cs1_4),
                  CourseBox(data: cs1_5),
                ],
              ),
              
              // الصف الثاني
              _buildCourseRow(
                [
                  CourseBox(data: cs1_6),
                  CourseBox(data: cs1_7),
                  CourseBox(data: cs1_8),
                  CourseBox(data: cs1_9),
                  CourseBox(data: cs1_10),
                  CourseBox(data: cs1_11),
                ],
              ),
            ],
          ),
          
          // --- السنة الثانية (Year 2) ---
          _buildYearSection(
            'السنة الثانية',
            [
              // الصف الثالث
              _buildCourseRow(
                [
                  const SizedBox(width: 53),
                  CourseBox(data: cs2_1),
                  CourseBox(data: cs2_2),
                  CourseBox(data: cs2_3),
                  CourseBox(data: cs2_4),
                  CourseBox(data: cs2_5),
                 
                ],
              ),
              
              // الصف الرابع
              _buildCourseRow(
                [
                  CourseBox(data: cs2_6),
                  CourseBox(data: cs2_7),
                  CourseBox(data: cs2_8),
                  CourseBox(data: cs2_9),
                  CourseBox(data: cs2_10),
                  CourseBox(data: cs2_11),
                  
                ],
              ),
            ],
          ),

          // --- السنة الثالثة (Year 3) ---
          _buildYearSection(
            'السنة الثالثة',
            [
              // الصف الخامس
              _buildCourseRow(
                [
                  CourseBox(data: cs3_1),
                  CourseBox(data: cs3_2),
                 
                  CourseBox(data: cs3_3),
                  CourseBox(data: cs3_4),
                   const SizedBox(width: 53),
                  CourseBox(data: cs3_5),
                ],
              ),

              // الصف السادس
              _buildCourseRow(
                [
                  CourseBox(data: cs3_6),
                  CourseBox(data: cs3_7),
                  CourseBox(data: cs3_8),
                  CourseBox(data: cs3_9),
                  CourseBox(data: cs3_10),
                  CourseBox(data: cs3_11),
                ],
              ),
            ],
          ),
          
          // --- السنة الرابعة (Year 4) ---
          _buildYearSection(
            'السنة الرابعة',
            [
              // الصف السابع
              _buildCourseRow(
                [
                  CourseBox(data: cs4_1),
                  const SizedBox(width: 53),
                  CourseBox(data: cs4_2),
                  CourseBox(data: cs4_3),
                  CourseBox(data: cs4_4),
                  CourseBox(data: cs4_5),
                ],
              ),

              // الصف الثامن
              _buildCourseRow(
                [
                  CourseBox(data: cs4_6),
                  CourseBox(data: cs4_7),
                  
                  CourseBox(data: cs4_8),
                   const SizedBox(width: 53),
                  CourseBox(data: cs4_9),
                  CourseBox(data: cs4_10),
                ],
              ),
            ],
          ),
        ],
      ),
    ),
                
              ],
            ),
          ),
        ],
      ),
    );
  }
}