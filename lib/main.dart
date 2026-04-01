import 'package:flutter/material.dart';

String calcTask1(
  double w1,
  double tv1,
  double w2,
  double tv2,
  double w3,
  double tv3,
  double w4,
  double tv4,
  double w5,
  double tv5,
  double kpmax,
  double wcb,
){
  double woc = w1 + w2 + w3 + w4 + w5;
  double tvoc = (w1 * tv1 + w2 * tv2 + w3 * tv3 + w4 * tv4 + w5 * tv5) / woc;
  double kaoc = woc * tvoc / 8760;
  double kpoc = kpmax / 8760;
  double wdk = 2 * woc * (kaoc + kpoc);
  double wdc = wdk + wcb;

  return "ОДНОКОЛОВА СИСТЕМА:\n"
    "Частота відмов: ${woc.toStringAsFixed(2)} рік⁻¹\n"
    "Середній час відновлення: ${tvoc.toStringAsFixed(2)} год\n"
    "Коеф. аварійного простою: ${(kaoc * 10000).toStringAsFixed(2)} * 10⁻⁴\n"
    "Коеф. планового простою: ${(kpoc * 10000).toStringAsFixed(2)} * 10⁻⁴\n\n"
    "ДВОКОЛОВА СИСТЕМА:\n"
    "Частота відмов (без секц. вимикача): ${(wdk * 10000).toStringAsFixed(2)} * 10⁻⁴ рік⁻¹\n"
    "Частота відмов (з секц. вимикачем): ${wdc.toStringAsFixed(4)} рік⁻¹\n";
}

String calcTask2(
  double Zpera,
  double Zperp,
  double omega,
  double tv,
  double kp,
  double Pm,
  double Tm,
) {
  double MWa = omega * tv * Pm * Tm;
  double MWp = kp * Pm * Tm;
  
  double MZ = (Zpera * MWa) + (Zperp * MWp);

  return "Мат. сподівання аварійного недовідпущення:\n"
    "${MWa.toStringAsFixed(2)} кВт·год\n\n"
    "Мат. сподівання планового недовідпущення:\n"
    "${MWp.toStringAsFixed(2)} кВт·год\n\n"
    "Сумарні очікувані збитки:\n"
    "${MZ.toStringAsFixed(2)} грн\n";
}

void main() {
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
     return MaterialApp(
      home: DefaultTabController(
        length: 2,
        child: Scaffold(
          appBar: AppBar(
            title: const Text("Лабораторна робота №5"),
            bottom: const TabBar(
              tabs: [
                Tab(text: "Завдання 1"),
                Tab(text: "Завдання 2"),
              ],
            )
          ),
          body: TabBarView(
            children: [
              // #1
              TaskPage(
                labels: const ["w1", "tv1", "w2", "tv2", "w3", "tv3", "w4", "tv4", "w5", "tv5", "kpmax", "wcb"],
                onCalculate: (Map<String, double> inputs) {
                  return calcTask1(
                    inputs["w1"] ?? 0.0,
                    inputs["tv1"] ?? 0.0,
                    inputs["w2"] ?? 0.0,
                    inputs["tv2"] ?? 0.0,
                    inputs["w3"] ?? 0.0,
                    inputs["tv3"] ?? 0.0,
                    inputs["w4"] ?? 0.0,
                    inputs["tv4"] ?? 0.0,
                    inputs["w5"] ?? 0.0,
                    inputs["tv5"] ?? 0.0,
                    inputs["kpmax"] ?? 0.0,
                    inputs["wcb"] ?? 0.0,
                  );
                },
              ), 
              // #2
              TaskPage(
                labels: const ["Zpera", "Zperp", "omega", "tv", "kp", "Pm", "Tm"],
                onCalculate: (Map<String, double> inputs) {
                  return calcTask2(
                    inputs["Zpera"] ?? 0.0,
                    inputs["Zperp"] ?? 0.0,
                    inputs["omega"] ?? 0.0,
                    inputs["tv"] ?? 0.0,
                    inputs["kp"] ?? 0.0,
                    inputs["Pm"] ?? 0.0,
                    inputs["Tm"] ?? 0.0,
                  );
                },
              )
            ],
          ),
        ),
      )
    );
  }
}


class TaskPage extends StatefulWidget {
  final List<String> labels;
  final String Function(Map<String, double> inputs) onCalculate;

  const TaskPage({
    super.key,
    required this.labels,
    required this.onCalculate,
  });

  @override
  State<TaskPage> createState() => _TaskPageState();
}

class _TaskPageState extends State<TaskPage> {
  Map<String, double> inputValues = {};
  String result = "Введіть дані та натисніть Calculate";

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            for (var label in widget.labels)
              InputRow(
                label: label,
                onSubmitGuess: (String value) {
                  inputValues[label] = double.tryParse(value.replaceAll(',', '.')) ?? 0.0;
                },
              ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                FocusManager.instance.primaryFocus?.unfocus();
                
                setState(() {
                  result = widget.onCalculate(inputValues);
                });
              },
              child: const Text("Calculate"),
            ),
            const SizedBox(height: 20),
            Text(
              result,
              style: const TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}


class InputRow extends StatelessWidget {
  const InputRow({super.key, required this.label, required this.onSubmitGuess});

  final void Function(String) onSubmitGuess;
  final String label;
  //final TextEditingController _textEditingController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0, horizontal: 16.0),
      child: Row(
        children: [
          SizedBox(
            width: 40,
            child: Text(
              label,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(
            child: TextField(
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: onSubmitGuess,
              decoration: const InputDecoration(
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(35)),
                ),
              ),
            )
          )
        ],
      ),
    );
  }
}



