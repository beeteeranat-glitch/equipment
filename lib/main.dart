import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const _primary = Color(0xFF2F5DAA);
const _surface = Color(0xFFF5F7FA);
const _success = Color(0xFF4CAF50);
const _error = Color(0xFFE53935);
const _text = Color(0xFF333333);
const _equipments = ['รถเข็น', 'เตียง', 'ถังออกซิเจน'];

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Yuemdai',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: _primary,
            primary: _primary,
            surface: _surface,
            error: _error,
          ),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: _primary,
            foregroundColor: Colors.white,
            centerTitle: true,
            elevation: 0,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: _surface,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFE0E0E0)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _primary, width: 2),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: _error),
            ),
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: _primary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 52),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              textStyle:
                  const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
          ),
          textTheme: const TextTheme(
            bodyMedium: TextStyle(color: _text, fontSize: 14),
            titleLarge: TextStyle(
              color: _text,
              fontSize: 22,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        home: const BorrowPage(),
      );
}

class BorrowPage extends StatefulWidget {
  const BorrowPage({super.key});

  @override
  State<BorrowPage> createState() => _BorrowPageState();
}

class _BorrowPageState extends State<BorrowPage> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _id = TextEditingController();
  final _days = TextEditingController();

  String? _equipment;
  bool _loading = false;

  int get _idLen => _id.text.replaceAll(RegExp(r'\D'), '').length;

  @override
  void initState() {
    super.initState();
    _id.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _name.dispose();
    _id.dispose();
    _days.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    await Future.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    setState(() => _loading = false);
    _showResult(
      context,
      success: true,
      message:
          'ยืม$_equipment สำเร็จ สำหรับ ${_name.text.trim()} จำนวน ${_days.text.trim()} วัน',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ระบบยืมอุปกรณ์การแพทย์')),
      body: Stack(
        children: [
          Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Card(
                  elevation: 0,
                  color: _surface,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: const BorderSide(color: Color(0xFFE8ECF0)),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text('แบบฟอร์มยืมอุปกรณ์',
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Text('กรุณากรอกข้อมูลให้ครบถ้วน',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodyMedium
                                  ?.copyWith(color: Colors.grey.shade600)),
                          const SizedBox(height: 24),
                          TextFormField(
                            controller: _name,
                            decoration: const InputDecoration(
                              labelText: 'ชื่อผู้ป่วย',
                              prefixIcon: Icon(Icons.person_outline),
                            ),
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'กรุณากรอกชื่อผู้ป่วย'
                                : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _id,
                            decoration: InputDecoration(
                              labelText: 'เลขบัตรประชาชน',
                              hintText: 'X-XXXX-XXXXX-XX-X',
                              prefixIcon: const Icon(Icons.badge_outlined),
                              suffix: Text(
                                '$_idLen/13',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _idLen == 13
                                      ? _success
                                      : _text.withOpacity(0.6),
                                  fontWeight: _idLen == 13
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [_IdFormatter()],
                            validator: (v) {
                              final d =
                                  (v ?? '').replaceAll(RegExp(r'\D'), '');
                              if (d.isEmpty) return 'กรุณากรอกเลขบัตรประชาชน';
                              if (d.length != 13) {
                                return 'เลขบัตรประชาชนต้องมี 13 หลัก';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 16),
                          DropdownButtonFormField<String>(
                            value: _equipment,
                            decoration: const InputDecoration(
                              labelText: 'ประเภทอุปกรณ์',
                              prefixIcon:
                                  Icon(Icons.medical_services_outlined),
                            ),
                            items: _equipments
                                .map((e) =>
                                    DropdownMenuItem(value: e, child: Text(e)))
                                .toList(),
                            onChanged: _loading
                                ? null
                                : (v) => setState(() => _equipment = v),
                            validator: (v) =>
                                v == null ? 'กรุณาเลือกประเภทอุปกรณ์' : null,
                          ),
                          const SizedBox(height: 16),
                          TextFormField(
                            controller: _days,
                            decoration: const InputDecoration(
                              labelText: 'จำนวนวันที่ยืม',
                              prefixIcon: Icon(Icons.calendar_today_outlined),
                              suffixText: 'วัน',
                            ),
                            keyboardType: TextInputType.number,
                            inputFormatters: [
                              FilteringTextInputFormatter.digitsOnly
                            ],
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'กรุณากรอกจำนวนวันที่ยืม';
                              }
                              final n = int.tryParse(v);
                              if (n == null || n <= 0) {
                                return 'กรุณากรอกจำนวนวันที่ถูกต้อง';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 32),
                          ElevatedButton(
                            onPressed: _loading ? null : _submit,
                            child: const Text('ยืม'),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (_loading)
            Container(
              color: Colors.black26,
              child: const Center(
                child: Card(
                  child: Padding(
                    padding: EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('กำลังดำเนินการ...'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

void _showResult(BuildContext context,
    {required bool success, required String message}) {
  final color = success ? _success : _error;
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
    behavior: SnackBarBehavior.floating,
    margin: const EdgeInsets.all(16),
    backgroundColor: Colors.transparent,
    elevation: 0,
    duration: const Duration(seconds: 4),
    content: Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: color.withOpacity(0.15),
            child: Icon(
              success ? Icons.check_rounded : Icons.close_rounded,
              color: color,
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  success ? 'ยืมสำเร็จ' : 'เกิดข้อผิดพลาด',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(message,
                    style: const TextStyle(
                        color: _text, fontSize: 13, height: 1.3)),
              ],
            ),
          ),
        ],
      ),
    ),
  ));
}

// format เลขบัตร X-XXXX-XXXXX-XX-X
class _IdFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue old, TextEditingValue neu) {
    final d = neu.text.replaceAll(RegExp(r'\D'), '').substring(
        0, neu.text.replaceAll(RegExp(r'\D'), '').length.clamp(0, 13));
    final parts = <String>[];
    const seg = [1, 4, 5, 2, 1];
    var i = 0;
    for (final n in seg) {
      if (i >= d.length) break;
      parts.add(d.substring(i, (i + n).clamp(0, d.length)));
      i += n;
    }
    final text = parts.join('-');
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }
}
