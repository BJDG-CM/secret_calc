import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:math_expressions/math_expressions.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:file_picker/file_picker.dart';
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p; // 파일 경로 다루기용

void main() {
  runApp(const SecretCalcApp());
}

class SecretCalcApp extends StatelessWidget {
  const SecretCalcApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: '계산기', // 앱 이름 설정
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF2F2F2),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF00C853)),
      ),
      home: const CalculatorScreen(),
    );
  }
}

// =======================
// 1. 계산기 화면 (스마트 괄호 적용)
// =======================
class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  String _expression = "";
  String _result = "0";

  void _onPressed(String text) {
    setState(() {
      if (text == "AC") {
        _expression = "";
        _result = "0";
      } else if (text == "⌫") {
        if (_expression.isNotEmpty) {
          _expression = _expression.substring(0, _expression.length - 1);
        }
      } else if (text == "=") {
        if (_expression == "0802") {
          _expression = "";
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const VaultScreen()),
          );
          return;
        }
        _calculateResult();
      } else if (text == "( )") {
        // [스마트 괄호 로직]
        // 여는 괄호 개수와 닫는 괄호 개수를 세서 자동으로 판단
        int openCount = _expression.split('(').length - 1;
        int closeCount = _expression.split(')').length - 1;

        if (_expression.isEmpty) {
          _expression += "(";
        } else {
          String lastChar = _expression[_expression.length - 1];
          // 마지막이 숫자이거나 닫는 괄호이고, 열린 게 더 많으면 -> 닫기
          if ((RegExp(r'[0-9)]').hasMatch(lastChar)) && openCount > closeCount) {
            _expression += ")";
          } else {
            // 그 외에는 -> 열기 (곱하기 기호 자동 추가 로직은 제외하고 단순하게)
            // 만약 숫자 뒤에 바로 여는 괄호가 오면 곱하기가 생략된 것으로 볼 수 있으나,
            // 여기서는 깔끔하게 괄호만 추가
             _expression += "(";
          }
        }
      } else {
        _expression += text;
      }
    });
  }

  void _calculateResult() {
    try {
      String finalExpression = _expression.replaceAll('×', '*').replaceAll('÷', '/');
      Parser p = Parser();
      Expression exp = p.parse(finalExpression);
      ContextModel cm = ContextModel();
      double eval = exp.evaluate(EvaluationType.REAL, cm);
      
      if (eval % 1 == 0) {
        _result = eval.toInt().toString();
      } else {
        _result = eval.toString();
      }
    } catch (e) {
      _result = "Error"; // 수식 오류 시
    }
  }

  Widget _buildButton(String text, {Color? textColor, Color? bgColor, bool isBold = false}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(6.0),
        child: Material(
          color: bgColor ?? Colors.white,
          shape: const CircleBorder(),
          elevation: 0,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: () {
              HapticFeedback.lightImpact();
              _onPressed(text);
            },
            child: Container(
              alignment: Alignment.center,
              height: 75,
              child: Text(
                text,
                style: GoogleFonts.notoSans(
                  fontSize: 24,
                  fontWeight: isBold ? FontWeight.w600 : FontWeight.w400,
                  color: textColor ?? Colors.black,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final greenColor = const Color(0xFF00C73C);
    final redColor = const Color(0xFFFF3B30);
    
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(24),
                alignment: Alignment.bottomRight,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(_expression, style: GoogleFonts.notoSans(fontSize: 28, color: Colors.grey)),
                    const SizedBox(height: 10),
                    Text(_result, style: GoogleFonts.notoSans(fontSize: 50, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            ),
            const Divider(height: 1, color: Colors.transparent),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 20),
              child: Column(
                children: [
                  Row(children: [
                    _buildButton("AC", textColor: redColor),
                    _buildButton("( )", textColor: greenColor), // 스마트 괄호 버튼
                    _buildButton("%", textColor: greenColor),
                    _buildButton("÷", textColor: greenColor, isBold: true),
                  ]),
                  Row(children: [
                    _buildButton("7"), _buildButton("8"), _buildButton("9"),
                    _buildButton("×", textColor: greenColor, isBold: true),
                  ]),
                  Row(children: [
                    _buildButton("4"), _buildButton("5"), _buildButton("6"),
                    _buildButton("-", textColor: greenColor, isBold: true),
                  ]),
                  Row(children: [
                    _buildButton("1"), _buildButton("2"), _buildButton("3"),
                    _buildButton("+", textColor: greenColor, isBold: true),
                  ]),
                  Row(children: [
                    _buildButton("+/-"), _buildButton("0"), _buildButton("."),
                    _buildButton("=", bgColor: greenColor, textColor: Colors.white, isBold: true),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =======================
// 2. 비밀 금고 (메모 + 파일)
// =======================
class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<String> _notes = [];
  List<String> _filePaths = []; // 숨겨진 파일들의 경로 리스트

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    _loadData();
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notes = prefs.getStringList('secret_notes') ?? [];
      _filePaths = prefs.getStringList('secret_files') ?? [];
    });
  }

  // --- 메모 기능 ---
  Future<void> _addNote(String text) async {
    if (text.isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notes.add(text);
    });
    await prefs.setStringList('secret_notes', _notes);
  }

  Future<void> _deleteNote(int index) async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _notes.removeAt(index);
    });
    await prefs.setStringList('secret_notes', _notes);
  }

  // --- 파일 숨기기 기능 ---
  Future<void> _pickAndHideFile() async {
    // 1. 파일 선택창 열기
    FilePickerResult? result = await FilePicker.platform.pickFiles();

    if (result != null) {
      File originalFile = File(result.files.single.path!);
      
      // 2. 앱 전용 비밀 폴더(Sandbox) 경로 가져오기
      final directory = await getApplicationDocumentsDirectory();
      final String secretPath = p.join(directory.path, result.files.single.name);

      // 3. 파일을 비밀 폴더로 복사 (숨기기)
      await originalFile.copy(secretPath);

      // 4. 경로 저장
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _filePaths.add(secretPath);
      });
      await prefs.setStringList('secret_files', _filePaths);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("파일을 금고로 옮겼습니다!")),
        );
      }
    }
  }

  Future<void> _openFile(String path) async {
    // 숨겨진 파일 열기
    await OpenFilex.open(path);
  }

  Future<void> _deleteFile(int index) async {
    // 파일 삭제 (앱 내부 데이터에서도 삭제)
    try {
      final file = File(_filePaths[index]);
      if (await file.exists()) {
        await file.delete();
      }
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _filePaths.removeAt(index);
      });
      await prefs.setStringList('secret_files', _filePaths);
    } catch (e) {
      // 오류 발생 시 목록에서만 제거
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Secret Vault"),
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(icon: Icon(Icons.note), text: "메모"),
            Tab(icon: Icon(Icons.folder_zip), text: "파일"),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // 탭 1: 메모장
          _buildNoteList(),
          // 탭 2: 파일 보관함
          _buildFileList(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: const Color(0xFF00C853),
        onPressed: () {
          if (_tabController.index == 0) {
            _showNoteDialog();
          } else {
            _pickAndHideFile();
          }
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildNoteList() {
    if (_notes.isEmpty) return const Center(child: Text("비밀 메모가 없습니다."));
    return ListView.builder(
      itemCount: _notes.length,
      itemBuilder: (ctx, i) => ListTile(
        title: Text(_notes[i]),
        trailing: IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () => _deleteNote(i),
        ),
      ),
    );
  }

  Widget _buildFileList() {
    if (_filePaths.isEmpty) return const Center(child: Text("숨겨진 파일이 없습니다."));
    return ListView.builder(
      itemCount: _filePaths.length,
      itemBuilder: (ctx, i) {
        String fileName = p.basename(_filePaths[i]); // 경로에서 파일명만 추출
        return ListTile(
          leading: const Icon(Icons.lock, color: Colors.orange),
          title: Text(fileName),
          subtitle: const Text("탭해서 열기"),
          onTap: () => _openFile(_filePaths[i]),
          trailing: IconButton(
            icon: const Icon(Icons.delete, color: Colors.red),
            onPressed: () => _deleteFile(i),
          ),
        );
      },
    );
  }

  void _showNoteDialog() {
    TextEditingController controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text("새 메모"),
        content: TextField(controller: controller, maxLines: 3),
        actions: [
          ElevatedButton(
            onPressed: () {
              _addNote(controller.text);
              Navigator.pop(ctx);
            },
            child: const Text("저장"),
          )
        ],
      ),
    );
  }
}