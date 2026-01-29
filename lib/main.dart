import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

// IMPORT YOUR GENERATED MODEL FILE HERE
// Make sure model_logic.dart is in the lib/ folder
import 'model_logic.dart'; 

void main() {
  runApp(const EvRangeApp());
}

class EvRangeApp extends StatelessWidget {
  const EvRangeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'EV Range Predictor',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        textTheme: GoogleFonts.poppinsTextTheme(),
      ),
      home: const LoginScreen(),
    );
  }
}

// ==========================================
// 1. MOCK AUTHENTICATION SCREEN
// ==========================================
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;

  void _login() async {
    setState(() => _isLoading = true);
    await Future.delayed(const Duration(seconds: 1)); // Mock delay
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const PredictionScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.teal.shade50,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
             constraints: const BoxConstraints(maxWidth: 400),
             child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.electric_car_rounded, size: 80, color: Colors.teal),
                const SizedBox(height: 20),
                Text(
                  "EV Pilot Web",
                  style: GoogleFonts.poppins(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.teal.shade900,
                  ),
                ),
                const SizedBox(height: 40),
                _buildTextField("Email", Icons.email, _emailController),
                const SizedBox(height: 16),
                _buildTextField("Password", Icons.lock, _passwordController, isPassword: true),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: FilledButton(
                    onPressed: _isLoading ? null : _login,
                    child: _isLoading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("Login", style: TextStyle(fontSize: 18)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, IconData icon, TextEditingController controller,
      {bool isPassword = false}) {
    return TextField(
      controller: controller,
      obscureText: isPassword,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: Colors.teal),
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.white,
      ),
    );
  }
}

// ==========================================
// 2. PREDICTION SCREEN (PURE DART LOGIC)
// ==========================================
class PredictionScreen extends StatefulWidget {
  const PredictionScreen({super.key});

  @override
  State<PredictionScreen> createState() => _PredictionScreenState();
}

class _PredictionScreenState extends State<PredictionScreen> {
  String? _predictionResult;

  // Controllers for Numerical Inputs
  final _batteryCapController = TextEditingController(text: "60.0");
  final _socController = TextEditingController(text: "50.0");
  final _distanceController = TextEditingController(text: "30.0");
  final _trafficController = TextEditingController(text: "1"); // 0=Low, 1=Med, 2=High
  final _tempController = TextEditingController(text: "25.0");
  final _windController = TextEditingController(text: "5.0");
  final _precipController = TextEditingController(text: "0.0");
  final _hourController = TextEditingController(text: "12");
  final _weekdayController = TextEditingController(text: "1"); // 0=Mon, 6=Sun

  // Dropdown Selections
  String _selectedRoad = "Dry";
  String _selectedWeather = "Clear";

  // Must match alphabetical order of training data
  final List<String> _roadConditions = ["Dry", "Ice", "Snow", "Wet"]; 
  final List<String> _weatherConditions = ["Clear", "Cloudy", "Rain"]; 

  void _predict() {
    try {
      // 1. Prepare Numerical Features
      List<double> numerical = [
        double.parse(_batteryCapController.text),
        double.parse(_socController.text),
        double.parse(_distanceController.text),
        double.parse(_trafficController.text),
        double.parse(_tempController.text),
        double.parse(_windController.text),
        double.parse(_precipController.text),
        double.parse(_hourController.text),
        double.parse(_weekdayController.text),
      ];

      // 2. Perform One-Hot Encoding
      List<double> roadEncoded = List.filled(_roadConditions.length, 0.0);
      roadEncoded[_roadConditions.indexOf(_selectedRoad)] = 1.0;

      List<double> weatherEncoded = List.filled(_weatherConditions.length, 0.0);
      weatherEncoded[_weatherConditions.indexOf(_selectedWeather)] = 1.0;

      List<double> inputData = [];
      inputData.addAll(roadEncoded);
      inputData.addAll(weatherEncoded);
      inputData.addAll(numerical);

      // 3. Call Model
      var result = score(inputData);

      // --- FIXED SECTION START ---
      double probSafe = 0.0;

      // Since Dart knows 'result' is a List, we access it directly.
      // Index 1 is usually the probability of the "Positive" class (Safe Trip).
      if (result is List) {
        probSafe = result.length > 1 ? result[1] : result[0];
      } else {
        // Fallback in case the model returns a single double instead of a list
        probSafe = (result as num).toDouble();
      }
      // --- FIXED SECTION END ---

      setState(() {
        _predictionResult = probSafe > 0.5 
            ? "Safe Trip ✅\n(Enough Battery)" 
            : "Warning ⚠️\n(Charge Needed)";
      });

    } catch (e) {
      setState(() => _predictionResult = "Error: $e");
      print(e);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Trip Calculator"),
        backgroundColor: Colors.teal,
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionHeader("Vehicle Status"),
                Row(
                  children: [
                    Expanded(child: _buildNumInput("Battery (kWh)", _batteryCapController)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildNumInput("SoC (%)", _socController)),
                  ],
                ),
                
                const SizedBox(height: 16),
                _buildSectionHeader("Trip Details"),
                Row(
                  children: [
                    Expanded(child: _buildNumInput("Distance (km)", _distanceController)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildNumInput("Traffic (0-2)", _trafficController)),
                  ],
                ),
                 const SizedBox(height: 10),
                 Row(
                  children: [
                    Expanded(child: _buildNumInput("Start Hour", _hourController)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildNumInput("Weekday (0-6)", _weekdayController)),
                  ],
                ),

                const SizedBox(height: 16),
                _buildSectionHeader("Environment"),
                Row(
                  children: [
                    Expanded(child: _buildNumInput("Temp (°C)", _tempController)),
                    const SizedBox(width: 10),
                    Expanded(child: _buildNumInput("Wind (m/s)", _windController)),
                  ],
                ),
                const SizedBox(height: 10),
                _buildNumInput("Precipitation (mm)", _precipController),

                const SizedBox(height: 16),
                _buildSectionHeader("Conditions"),
                _buildDropdown("Road Condition", _selectedRoad, _roadConditions, (v) => setState(() => _selectedRoad = v!)),
                const SizedBox(height: 10),
                _buildDropdown("Weather", _selectedWeather, _weatherConditions, (v) => setState(() => _selectedWeather = v!)),

                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.teal,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    onPressed: _predict,
                    child: const Text("Analyze Trip", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  ),
                ),

                if (_predictionResult != null) ...[
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: _predictionResult!.contains("Safe") ? Colors.green.shade100 : Colors.red.shade100,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: _predictionResult!.contains("Safe") ? Colors.green : Colors.red, 
                        width: 2
                      ),
                    ),
                    child: Text(
                      _predictionResult!,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.poppins(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(title, style: TextStyle(color: Colors.teal.shade700, fontWeight: FontWeight.bold)),
    );
  }

  Widget _buildNumInput(String label, TextEditingController controller) {
    return TextField(
      controller: controller,
      keyboardType: TextInputType.number,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        fillColor: Colors.white,
        filled: true,
      ),
    );
  }

  Widget _buildDropdown(String label, String value, List<String> items, Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items.map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
        fillColor: Colors.white,
        filled: true,
      ),
    );
  }
}