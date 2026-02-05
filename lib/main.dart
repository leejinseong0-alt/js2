import 'package:flutter/material.dart';
import 'dart:math';

void main() => runApp(const LuckyLottoApp());

class LuckyLottoApp extends StatelessWidget {
  const LuckyLottoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.redAccent),
      home: const LottoMachine(),
    );
  }
}

class LottoMachine extends StatefulWidget {
  const LottoMachine({super.key});

  @override
  State<LottoMachine> createState() => _LottoMachineState();
}

class _LottoMachineState extends State<LottoMachine> {
  List<int> numbers = List.generate(15, (index) => index + 1);
  int? lowProbabilityNum; 
  int? displayWinner;
  bool isRolling = false;
  double _shakeOffset = 0.0;

  int getWeightedRandom() {
    if (numbers.isEmpty) return 0;
    List<int> weightedPool = [];
    for (var n in numbers) {
      if (n == lowProbabilityNum) {
        weightedPool.add(n);
      } else {
        for (int i = 0; i < 10; i++) {
          weightedPool.add(n);
        }
      }
    }
    return weightedPool[Random().nextInt(weightedPool.length)];
  }

  void startDrawing() async {
    if (numbers.isEmpty) return;
    setState(() {
      isRolling = true;
      displayWinner = null;
    });

    for (int i = 0; i < 50; i++) {
      await Future.delayed(const Duration(milliseconds: 50));
      if (!mounted) return;
      setState(() {
        displayWinner = numbers[Random().nextInt(numbers.length)];
      });
    }

    setState(() {
      displayWinner = getWeightedRandom();
      isRolling = false;
      _shakeOffset = 15.0;
    });
    
    await Future.delayed(const Duration(milliseconds: 100));
    setState(() => _shakeOffset = 0.0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF0F2F5),
      appBar: AppBar(
        title: const Text("🎰 LOTTO", 
          style: TextStyle(fontWeight: FontWeight.w900, color: Colors.white)),
        centerTitle: true,
        backgroundColor: Colors.redAccent,
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          const Text("💡 번호를 길게 눌러 '대박복권(저확률)'으로 지정하세요", 
            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
          const SizedBox(height: 15),
          
          Expanded(
            flex: 2,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SingleChildScrollView(
                child: Wrap(
                  spacing: 15,
                  runSpacing: 15,
                  alignment: WrapAlignment.center,
                  children: numbers.map((n) {
                    bool isLow = n == lowProbabilityNum;
                    return GestureDetector(
                      onLongPress: () {
                        setState(() => lowProbabilityNum = isLow ? null : n);
                      },
                      child: Container(
                        width: 70,
                        height: 70,
                        decoration: BoxDecoration(
                          color: isLow ? Colors.black87 : Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: isLow ? Colors.red : Colors.amber, width: 4),
                          boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
                        ),
                        child: Stack(
                          children: [
                            Center(child: Text('$n', 
                              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, 
                              color: isLow ? Colors.white : Colors.black87))),
                            if (isLow) const Positioned(bottom: 5, left: 20, child: Text("LOW", style: TextStyle(color: Colors.red, fontSize: 10, fontWeight: FontWeight.bold))),
                            Positioned(
                              right: -2, top: -2,
                              child: GestureDetector(
                                onTap: () => setState(() => numbers.remove(n)),
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(color: Colors.redAccent, shape: BoxShape.circle),
                                  child: const Icon(Icons.close, size: 18, color: Colors.white),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),

          // --- 수정된 영역 ---
          Expanded(
            flex: 3,
            child: Center(
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 100),
                transform: Matrix4.translationValues(_shakeOffset, 0, 0),
                width: 220, // 280 -> 220으로 축소
                height: 220, // 280 -> 220으로 축소
                decoration: BoxDecoration(
                  color: Colors.white,
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFFFD700), width: 10), // 테두리도 약간 얇게
                  boxShadow: [BoxShadow(color: Colors.orange.withOpacity(0.4), blurRadius: 40)],
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(isRolling ? "운명의 회전..." : "당첨 결과", 
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(displayWinner == null ? "?" : "$displayWinner",
                        style: const TextStyle(
                          fontSize: 80, // 폰트 크기 100 -> 80으로 축소
                          fontWeight: FontWeight.w900, 
                          color: Colors.redAccent,
                          height: 1.1, // 텍스트 상하 간격 조절
                        )),
                    ],
                  ),
                ),
              ),
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(bottom: 40),
            child: SizedBox(
              width: 220, // 280 -> 220으로 축소
              height: 60, // 75 -> 60으로 축소
              child: ElevatedButton(
                onPressed: isRolling ? null : startDrawing,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)), // 더 둥글게
                  elevation: 5,
                ),
                child: Text(isRolling ? "추첨 중..." : "번호 뽑기", 
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)), // 폰트 26 -> 20 축소
              ),
            ),
          ),
          // -----------------
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            int next = numbers.isEmpty ? 1 : numbers.reduce(max) + 1;
            numbers.add(next);
            numbers.sort();
          });
        },
        backgroundColor: Colors.amber,
        child: const Icon(Icons.add),
      ),
    );
  }
}