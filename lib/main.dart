import 'package:flutter/material.dart';

void main() => runApp(const BMICalculatorApp());

class BMICalculatorApp extends StatelessWidget {
  const BMICalculatorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const BMICalculatorScreen(),
    );
  }
}

class BMICalculatorScreen extends StatefulWidget {
  const BMICalculatorScreen({super.key});

  @override
  State<BMICalculatorScreen> createState() => _BMICalculatorScreenState();
}

class _BMICalculatorScreenState extends State<BMICalculatorScreen> {
  final weightController = TextEditingController();
  final heightController = TextEditingController(); // for m or cm
  final feetController = TextEditingController();
  final inchController = TextEditingController();

  String weightUnit = "kg";
  String heightUnit = "cm";

  double? bmi;
  String bmiCategory = "";
  Color categoryColor = Colors.grey;

  void normalizeInches() {
    if (inchController.text.isEmpty) return;
    double inches = double.tryParse(inchController.text) ?? 0;

    if (inches >= 12) {
      int extraFeet = (inches / 12).floor();
      double remainingInches = inches % 12;

      feetController.text =
          ((double.tryParse(feetController.text) ?? 0) + extraFeet).toString();
      inchController.text = remainingInches.toStringAsFixed(1);
    }
  }

  void calculateBMI() {
    try {
      double weight =
          double.tryParse(weightController.text.trim()) ?? -1; // invalid check
      if (weight <= 0) {
        showError("Please enter valid weight.");
        return;
      }

      if (weightUnit == "lb") {
        weight = weight * 0.45359237;
      }

      double heightM = 0;

      if (heightUnit == "m") {
        double h = double.tryParse(heightController.text) ?? -1;
        if (h <= 0) return showError("Invalid height.");
        heightM = h;
      } else if (heightUnit == "cm") {
        double h = double.tryParse(heightController.text) ?? -1;
        if (h <= 0) return showError("Invalid height.");
        heightM = h / 100.0;
      } else {
        double ft = double.tryParse(feetController.text) ?? -1;
        double inch = double.tryParse(inchController.text) ?? 0;
        if (ft <= 0) return showError("Enter valid feet.");

        heightM = ((ft * 12) + inch) * 0.0254;
      }

      double result = weight / (heightM * heightM);

      setState(() {
        bmi = double.parse(result.toStringAsFixed(1));
      });

      updateBMICategory();

    } catch (e) {
      showError("Invalid input.");
    }
  }

  void updateBMICategory() {
    if (bmi == null) return;

    if (bmi! < 18.5) {
      bmiCategory = "Underweight";
      categoryColor = Colors.blue;
    } else if (bmi! < 25) {
      bmiCategory = "Normal";
      categoryColor = Colors.green;
    } else if (bmi! < 30) {
      bmiCategory = "Overweight";
      categoryColor = Colors.orange;
    } else {
      bmiCategory = "Obese";
      categoryColor = Colors.red;
    }
  }

  void showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("BMI Calculator")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Weight"),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: weightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: "Enter weight", hintText: "e.g., 70.5"),
                  ),
                ),
                const SizedBox(width: 10),
                DropdownButton(
                  value: weightUnit,
                  items: const [
                    DropdownMenuItem(value: "kg", child: Text("kg")),
                    DropdownMenuItem(value: "lb", child: Text("lb")),
                  ],
                  onChanged: (value) {
                    setState(() => weightUnit = value!);
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),
            const Text("Height"),
            Row(
              children: [
                DropdownButton(
                  value: heightUnit,
                  items: const [
                    DropdownMenuItem(value: "m", child: Text("Meter (m)")),
                    DropdownMenuItem(value: "cm", child: Text("Centimeter (cm)")),
                    DropdownMenuItem(value: "ft", child: Text("Feet + Inch")),
                  ],
                  onChanged: (value) {
                    setState(() => heightUnit = value!);
                  },
                ),
              ],
            ),

            if (heightUnit == "m" || heightUnit == "cm")
              TextField(
                controller: heightController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                    labelText:
                    heightUnit == "m" ? "Height (m)" : "Height (cm)"),
              ),

            if (heightUnit == "ft")
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: feetController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Feet"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: inchController,
                      onChanged: (_) => setState(() => normalizeInches()),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: "Inches"),
                    ),
                  ),
                ],
              ),

            const SizedBox(height: 25),

            Center(
              child: ElevatedButton(
                onPressed: calculateBMI,
                child: const Text("Calculate BMI"),
              ),
            ),

            const SizedBox(height: 25),

            if (bmi != null)
              Card(
                color: categoryColor.withOpacity(0.2),
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Text("Your BMI: $bmi",
                          style: const TextStyle(
                              fontSize: 28, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 10),
                      Chip(
                        label: Text(
                          bmiCategory,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16),
                        ),
                        backgroundColor: categoryColor,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
