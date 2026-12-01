import 'package:flutter/material.dart';

void main() {
  runApp(const CalculosEletricosApp());
}

class CalculosEletricosApp extends StatelessWidget {
  const CalculosEletricosApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cálculos Elétricos',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2F6FED),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF5F7FB),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _selectedIndex = 0;

  final List<Widget> _pages = const [
    CalculadoraPage(),
    HistoricoPage(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(child: _pages[_selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() => _selectedIndex = index);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.calculate_outlined),
            selectedIcon: Icon(Icons.calculate),
            label: 'Calcular',
          ),
          NavigationDestination(
            icon: Icon(Icons.history_outlined),
            selectedIcon: Icon(Icons.history),
            label: 'Histórico',
          ),
        ],
      ),
    );
  }
}

class CalculadoraPage extends StatefulWidget {
  const CalculadoraPage({super.key});

  @override
  State<CalculadoraPage> createState() => _CalculadoraPageState();
}

class _CalculadoraPageState extends State<CalculadoraPage> {
  final _voltageController = TextEditingController();
  final _currentController = TextEditingController();
  final _resistanceController = TextEditingController();
  final _powerController = TextEditingController();
  final _hoursController = TextEditingController();
  String _system = 'Monofásico';
  String _result = 'Informe os dados para calcular';

  @override
  void dispose() {
    for (final controller in [
      _voltageController,
      _currentController,
      _resistanceController,
      _powerController,
      _hoursController,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  double? _number(TextEditingController controller) {
    return double.tryParse(controller.text.trim().replaceAll(',', '.'));
  }

  void _calculate() {
    final voltage = _number(_voltageController);
    final current = _number(_currentController);
    final resistance = _number(_resistanceController);

    setState(() {
      if (voltage != null && current != null) {
        final factor = _system == 'Trifásico' ? 1.732 : 1.0;
        final power = voltage * current * factor;
        _powerController.text = power.toStringAsFixed(2);
        _result = 'Potência aparente: ${power.toStringAsFixed(2)} VA';
      } else if (voltage != null && resistance != null && resistance > 0) {
        final current = voltage / resistance;
        final power = voltage * current;
        _currentController.text = current.toStringAsFixed(3);
        _powerController.text = power.toStringAsFixed(2);
        _result = 'Corrente: ${current.toStringAsFixed(3)} A\n'
            'Potência: ${power.toStringAsFixed(2)} W';
      } else if (current != null && resistance != null) {
        final voltage = current * resistance;
        final power = voltage * current;
        _voltageController.text = voltage.toStringAsFixed(2);
        _powerController.text = power.toStringAsFixed(2);
        _result = 'Tensão: ${voltage.toStringAsFixed(2)} V\n'
            'Potência: ${power.toStringAsFixed(2)} W';
      } else {
        _result = 'Preencha pelo menos tensão e corrente,\n'
            'ou tensão e resistência, ou corrente e resistência.';
        return;
      }

      final power = _number(_powerController);
      final hours = _number(_hoursController);
      if (power != null && hours != null) {
        final kwh = power * hours / 1000;
        _result = '$_result\nConsumo: ${kwh.toStringAsFixed(3)} kWh';
      }
    });
  }

  void _clear() {
    setState(() {
      for (final controller in [
        _voltageController,
        _currentController,
        _resistanceController,
        _powerController,
        _hoursController,
      ]) {
        controller.clear();
      }
      _result = 'Informe os dados para calcular';
    });
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Cálculos Elétricos',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        const Text(
          'Lei de Ohm e consumo de energia',
          style: TextStyle(color: Colors.black54),
        ),
        const SizedBox(height: 20),
        SegmentedButton<String>(
          segments: const [
            ButtonSegment(value: 'Monofásico', label: Text('Monofásico')),
            ButtonSegment(value: 'Trifásico', label: Text('Trifásico')),
          ],
          selected: {_system},
          onSelectionChanged: (values) {
            setState(() => _system = values.first);
          },
        ),
        const SizedBox(height: 16),
        _InputCard(children: [
          _NumberField(label: 'Tensão', unit: 'V', controller: _voltageController),
          _NumberField(label: 'Corrente', unit: 'A', controller: _currentController),
        ]),
        const SizedBox(height: 12),
        _InputCard(children: [
          _NumberField(label: 'Resistência', unit: 'Ω', controller: _resistanceController),
          _NumberField(label: 'Potência', unit: 'W', controller: _powerController),
        ]),
        const SizedBox(height: 12),
        _InputCard(children: [
          _NumberField(label: 'Tempo de uso', unit: 'h/dia', controller: _hoursController),
        ]),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF1FF),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(
            _result,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _clear,
                child: const Text('Limpar'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: _calculate,
                icon: const Icon(Icons.flash_on),
                label: const Text('Calcular'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _InputCard extends StatelessWidget {
  final List<Widget> children;

  const _InputCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E9F0)),
      ),
      child: Row(
        children: children
            .map((child) => Expanded(child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: child,
                )))
            .toList(),
      ),
    );
  }
}

class _NumberField extends StatelessWidget {
  final String label;
  final String unit;
  final TextEditingController controller;

  const _NumberField({
    required this.label,
    required this.unit,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: unit,
        filled: true,
        fillColor: const Color(0xFFF8F9FC),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

class HistoricoPage extends StatelessWidget {
  const HistoricoPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Histórico',
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 20),
          Center(
            child: Column(
              children: [
                Icon(Icons.history_toggle_off, size: 64, color: Colors.black38),
                SizedBox(height: 12),
                Text('Nenhum cálculo registrado'),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
