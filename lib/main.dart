import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'parking_data.dart'; // make sure you have this file inside lib/

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final alreadyRegistered = prefs.containsKey('car_number');
  runApp(MyApp(alreadyRegistered: alreadyRegistered));
}

class MyApp extends StatelessWidget {
  final bool alreadyRegistered;
  const MyApp({super.key, required this.alreadyRegistered});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Smart Airport Parking',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: alreadyRegistered ? const HomePage() : const LoginPage(),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _carController = TextEditingController();
  final _phoneController = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _carController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _saveAndContinue({bool demo = false}) async {
    if (!demo && !_formKey.currentState!.validate()) return;

    setState(() => _saving = true);
    final prefs = await SharedPreferences.getInstance();

    if (demo) {
      await prefs.setString('user_name', 'Demo User');
      await prefs.setString('car_number', 'DEMO-000');
      await prefs.setString('phone', '0000000000');
    } else {
      await prefs.setString('user_name', _nameController.text.trim());
      await prefs.setString(
          'car_number', _carController.text.trim().toUpperCase());
      await prefs.setString('phone', _phoneController.text.trim());
    }

    setState(() => _saving = false);

    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const HomePage()),
    );
  }

  String? _validateCar(String? v) {
    if (v == null || v.trim().isEmpty) return 'Please enter your car number';
    final pattern = RegExp(r'^[A-Za-z0-9\- ]{3,12}$');
    if (!pattern.hasMatch(v.trim())) return 'Invalid car number format';
    return null;
  }

  String? _validatePhone(String? v) {
    if (v == null || v.trim().isEmpty) return 'Please enter phone number';
    final digits = v.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7) return 'Enter a valid phone number';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      appBar: AppBar(title: const Text('Register Vehicle')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: width > 700 ? 600 : width),
            child: Card(
              elevation: 6,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(18.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Welcome 👋',
                        style: TextStyle(
                            fontSize: 22, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                          'Register your vehicle to continue (or skip for demo).'),
                      const SizedBox(height: 18),

                      TextFormField(
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Your name',
                          prefixIcon: Icon(Icons.person),
                          border: OutlineInputBorder(),
                        ),
                        validator: (v) =>
                            (v == null || v.trim().isEmpty)
                                ? 'Enter your name'
                                : null,
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _carController,
                        textInputAction: TextInputAction.next,
                        decoration: const InputDecoration(
                          labelText: 'Car number (e.g., KA01AB1234)',
                          prefixIcon: Icon(Icons.directions_car),
                          border: OutlineInputBorder(),
                        ),
                        textCapitalization: TextCapitalization.characters,
                        validator: _validateCar,
                      ),
                      const SizedBox(height: 12),

                      TextFormField(
                        controller: _phoneController,
                        textInputAction: TextInputAction.done,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Contact phone',
                          prefixIcon: Icon(Icons.phone),
                          border: OutlineInputBorder(),
                        ),
                        validator: _validatePhone,
                      ),
                      const SizedBox(height: 18),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _saving
                              ? null
                              : () => _saveAndContinue(demo: false),
                          icon: _saving
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                      strokeWidth: 2))
                              : const Icon(Icons.check),
                          label: const Padding(
                            padding: EdgeInsets.symmetric(vertical: 14.0),
                            child: Text('Register & Continue'),
                          ),
                        ),
                      ),

                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: _saving
                            ? null
                            : () => _saveAndContinue(demo: true),
                        child: const Text('Skip for demo'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  String name = '';
  String car = '';
  String phone = '';

  @override
  void initState() {
    super.initState();
    _loadUser();
  }

  Future<void> _loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      name = prefs.getString('user_name') ?? '';
      car = prefs.getString('car_number') ?? '';
      phone = prefs.getString('phone') ?? '';
    });
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_name');
    await prefs.remove('car_number');
    await prefs.remove('phone');
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Smart Airport Parking'),
        actions: [
          IconButton(onPressed: _logout, icon: const Icon(Icons.logout)),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: Text(name.isEmpty ? 'No name' : name),
                subtitle: Text('Car: $car\nPhone: $phone'),
                isThreeLine: true,
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const FlightDetailsPage()),
                );
              },
              icon: const Icon(Icons.flight_takeoff),
              label: const Text('Enter Flight Details →'),
            ),
          ],
        ),
      ),
    );
  }
}

class FlightDetailsPage extends StatefulWidget {
  const FlightDetailsPage({super.key});

  @override
  State<FlightDetailsPage> createState() => _FlightDetailsPageState();
}

class _FlightDetailsPageState extends State<FlightDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  final _flightController = TextEditingController();
  final _gateController = TextEditingController();
  DateTime? _departure;

  @override
  void dispose() {
    _flightController.dispose();
    _gateController.dispose();
    super.dispose();
  }

  Future<void> _pickDeparture() async {
    final now = DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: now.subtract(const Duration(days: 1)),
      lastDate: now.add(const Duration(days: 365)),
    );
    if (date == null) return;
    final time =
        await showTimePicker(context: context, initialTime: TimeOfDay.now());
    if (time == null) return;
    setState(() =>
        _departure = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  void _saveDetails() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).push(MaterialPageRoute(
        builder: (_) => SlotRecommendationPage(
              flightNumber: _flightController.text.trim(),
              gate: _gateController.text.trim(),
              departure: _departure,
            )));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Flight Details')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _flightController,
                decoration: const InputDecoration(
                    labelText: 'Flight number', prefixIcon: Icon(Icons.flight)),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter flight number' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _gateController,
                decoration: const InputDecoration(
                    labelText: 'Gate (e.g., Gate1)',
                    prefixIcon: Icon(Icons.location_on)),
                validator: (v) =>
                    v == null || v.trim().isEmpty ? 'Enter gate' : null,
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(_departure == null
                    ? 'Select departure date & time'
                    : _departure.toString()),
                trailing: ElevatedButton(
                    onPressed: _pickDeparture, child: const Text('Pick')),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                  onPressed: _saveDetails,
                  child: const Text('Find Best Slot')),
            ],
          ),
        ),
      ),
    );
  }
}

class SlotRecommendationPage extends StatefulWidget {
  final String flightNumber;
  final String gate;
  final DateTime? departure;

  const SlotRecommendationPage({
    super.key,
    required this.flightNumber,
    required this.gate,
    required this.departure,
  });

  @override
  State<SlotRecommendationPage> createState() =>
      _SlotRecommendationPageState();
}

class _SlotRecommendationPageState extends State<SlotRecommendationPage> {
  Map<String, dynamic>? recommendedSlot;

  @override
  void initState() {
    super.initState();
    _recommendSlot();
  }

  void _recommendSlot() {
    final gateSlots = parkingSlots
        .where((slot) =>
            slot['zone'].toString().toLowerCase() ==
            widget.gate.toLowerCase())
        .toList();

    gateSlots.sort((a, b) =>
        (a['distance_to_gate'] as int).compareTo(b['distance_to_gate'] as int));

    for (var slot in gateSlots) {
      if (slot['occupied'] == false) {
        setState(() => recommendedSlot = slot);
        return;
      }
    }

    final allFree = parkingSlots.where((slot) => slot['occupied'] == false);
    if (allFree.isNotEmpty) {
      final nearest = allFree.reduce((a, b) =>
          (a['distance_to_gate'] < b['distance_to_gate']) ? a : b);
      setState(() => recommendedSlot = nearest);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Slot Recommendation')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: recommendedSlot == null
            ? const Center(child: Text('No available slots found!'))
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Flight: ${widget.flightNumber}\n'
                    'Gate: ${widget.gate}\n'
                    'Departure: ${widget.departure ?? "Not set"}',
                    style: const TextStyle(fontSize: 16),
                  ),
                  const SizedBox(height: 20),
                  Card(
                    elevation: 4,
                    child: ListTile(
                      leading: const Icon(Icons.local_parking,
                          color: Colors.blue),
                      title:
                          Text('Recommended Slot: ${recommendedSlot!['slot_id']}'),
                      subtitle: Text(
                        'Zone: ${recommendedSlot!['zone']}\n'
                        'Distance to gate: ${recommendedSlot!['distance_to_gate']} meters',
                      ),
                      trailing: ElevatedButton(
                        onPressed: () {
                          setState(() => recommendedSlot!['occupied'] = true);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                  'Slot ${recommendedSlot!['slot_id']} reserved successfully!'),
                            ),
                          );
                        },
                        child: const Text('Reserve'),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Expanded(
                    child: GridView.builder(
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 4,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemCount: parkingSlots.length,
                      itemBuilder: (context, index) {
                        final slot = parkingSlots[index];
                        final isRecommended =
                            slot['slot_id'] == recommendedSlot!['slot_id'];

                        Color color;
                        if (slot['occupied'] == true) {
                          color = Colors.red;
                        } else if (isRecommended) {
                          color = Colors.yellow;
                        } else {
                          color = Colors.green;
                        }

                        return Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: color,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            slot['slot_id'],
                            style: const TextStyle(color: Colors.black),
                          ),
                        );
                      },
                    ),
                  )
                ],
              ),
      ),
    );
  }
}
