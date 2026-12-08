import 'dart:async';

import 'package:flutter/material.dart';

import 'camera_screen.dart';
import 'esp32_client.dart';
import 'settings_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const RustechApp());
}

class RustechApp extends StatelessWidget {
  const RustechApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RUSTECH Robot',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF00B4D8),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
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
  final SettingsStore _store = SettingsStore();
  late final Esp32Client _client;

  String _baseUrl = SettingsStore.defaultBaseUrl;
  bool _online = false;
  int _tab = 0;
  Timer? _pingTimer;

  @override
  void initState() {
    super.initState();
    _client = Esp32Client(_baseUrl);
    _loadBaseUrl();
    _pingTimer = Timer.periodic(
      const Duration(seconds: 5),
      (_) => _refreshPing(),
    );
  }

  @override
  void dispose() {
    _pingTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadBaseUrl() async {
    final url = await _store.loadBaseUrl();
    if (!mounted) return;
    setState(() {
      _baseUrl = url;
      _client.baseUrl = url;
    });
    _refreshPing();
  }

  Future<void> _refreshPing() async {
    final ok = await _client.ping();
    if (mounted) {
      setState(() => _online = ok);
    }
  }

  Future<void> _editBaseUrl() async {
    final controller = TextEditingController(text: _baseUrl);

    final result = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('IP ng Robot'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.url,
          decoration: const InputDecoration(
            labelText: 'ESP32 IP o URL',
            hintText: '192.168.4.1',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, controller.text),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == null) return;

    var value = result.trim();
    if (value.isEmpty) return;
    if (!value.startsWith('http://') && !value.startsWith('https://')) {
      value = 'http://$value';
    }

    await _store.saveBaseUrl(value);
    if (!mounted) return;

    setState(() {
      _baseUrl = value;
      _client.baseUrl = value;
    });
    _refreshPing();
  }

  void _send(String dir, {int? servo, int? track, int? ms}) {
    _client.command(dir, servo: servo, track: track, ms: ms);
  }

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      ControlScreen(
        online: _online,
        baseUrl: _baseUrl,
        onRefresh: _refreshPing,
        onEditIp: _editBaseUrl,
        onCommand: _send,
      ),
      const CameraScreen(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('RUSTECH Robot'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Chip(
                avatar: CircleAvatar(
                  radius: 6,
                  backgroundColor:
                      _online ? Colors.greenAccent : Colors.redAccent,
                ),
                label: Text(_online ? 'Online' : 'Offline'),
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.gamepad),
            label: 'Control',
          ),
          NavigationDestination(
            icon: Icon(Icons.videocam),
            label: 'Camera',
          ),
        ],
      ),
    );
  }
}

class ControlScreen extends StatefulWidget {
  const ControlScreen({
    super.key,
    required this.online,
    required this.baseUrl,
    required this.onRefresh,
    required this.onEditIp,
    required this.onCommand,
  });

  final bool online;
  final String baseUrl;
  final VoidCallback onRefresh;
  final VoidCallback onEditIp;
  final void Function(String dir, {int? servo, int? track, int? ms})
      onCommand;

  @override
  State<ControlScreen> createState() => _ControlScreenState();
}

class _ControlScreenState extends State<ControlScreen> {
  double _servo = 90;

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: ListTile(
            leading: const Icon(Icons.wifi),
            title: Text(widget.baseUrl.replaceFirst('http://', '')),
            subtitle: Text(
              widget.online
                  ? 'Nakakonekta sa ESP32'
                  : 'Hindi maabot ang ESP32',
            ),
            trailing: IconButton(
              onPressed: widget.onEditIp,
              icon: const Icon(Icons.edit),
            ),
            onTap: widget.onEditIp,
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: TextButton.icon(
            onPressed: widget.onRefresh,
            icon: const Icon(Icons.refresh),
            label: const Text('I-refresh ang status'),
          ),
        ),
        const SizedBox(height: 8),
        _Dpad(onCommand: widget.onCommand),
        const SizedBox(height: 20),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          alignment: WrapAlignment.center,
          children: [
            _CmdButton(
              label: 'SPIN',
              icon: Icons.rotate_right,
              onPressed: () => widget.onCommand('SPIN'),
            ),
            _CmdButton(
              label: 'AUTO',
              icon: Icons.auto_awesome,
              onPressed: () => widget.onCommand('AUTO'),
            ),
            _CmdButton(
              label: 'DANCE',
              icon: Icons.music_note,
              onPressed: () => widget.onCommand('DANCE'),
            ),
            _CmdButton(
              label: 'WAKE',
              icon: Icons.wb_sunny,
              onPressed: () => widget.onCommand('WAKE'),
            ),
            _CmdButton(
              label: 'SLEEP',
              icon: Icons.bedtime,
              onPressed: () => widget.onCommand('SLEEP_ON'),
            ),
            _CmdButton(
              label: 'STOP',
              icon: Icons.stop,
              onPressed: () => widget.onCommand('STOP'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Servo (ulo): ${_servo.round()}°'),
                Slider(
                  value: _servo,
                  min: 0,
                  max: 180,
                  divisions: 180,
                  label: '${_servo.round()}°',
                  onChanged: (v) => setState(() => _servo = v),
                  onChangeEnd: (v) =>
                      widget.onCommand('SERVO', servo: v.round()),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Sounds / testing'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    _CmdButton(
                      label: 'PLAY #1',
                      icon: Icons.play_arrow,
                      onPressed: () =>
                          widget.onCommand('PLAY', track: 1),
                    ),
                    _CmdButton(
                      label: 'SAY #1',
                      icon: Icons.record_voice_over,
                      onPressed: () =>
                          widget.onCommand('SAY', track: 1),
                    ),
                    _CmdButton(
                      label: 'SHAKE',
                      icon: Icons.vibration,
                      onPressed: () => widget.onCommand('SHAKE', ms: 800),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Dpad extends StatelessWidget {
  const _Dpad({required this.onCommand});

  final void Function(String dir, {int? servo, int? track, int? ms})
      onCommand;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _HoldButton(
          label: 'FORWARD',
          icon: Icons.keyboard_arrow_up,
          onSend: () => onCommand('FORWARD'),
          onStop: () => onCommand('STOP'),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _HoldButton(
              label: 'LEFT',
              icon: Icons.keyboard_arrow_left,
              onSend: () => onCommand('LEFT'),
              onStop: () => onCommand('STOP'),
            ),
            const SizedBox(width: 72, height: 72),
            _HoldButton(
              label: 'RIGHT',
              icon: Icons.keyboard_arrow_right,
              onSend: () => onCommand('RIGHT'),
              onStop: () => onCommand('STOP'),
            ),
          ],
        ),
        _HoldButton(
          label: 'BACKWARD',
          icon: Icons.keyboard_arrow_down,
          onSend: () => onCommand('BACKWARD'),
          onStop: () => onCommand('STOP'),
        ),
      ],
    );
  }
}

class _HoldButton extends StatelessWidget {
  const _HoldButton({
    required this.label,
    required this.icon,
    required this.onSend,
    required this.onStop,
  });

  final String label;
  final IconData icon;
  final VoidCallback onSend;
  final VoidCallback onStop;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Tooltip(
      message: label,
      child: GestureDetector(
        onTapDown: (_) => onSend(),
        onTapUp: (_) => onStop(),
        onTapCancel: onStop,
        child: Container(
          width: 72,
          height: 72,
          decoration: BoxDecoration(
            color: scheme.primaryContainer,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Icon(icon, size: 40, color: scheme.onPrimaryContainer),
        ),
      ),
    );
  }
}

class _CmdButton extends StatelessWidget {
  const _CmdButton({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return FilledButton.tonalIcon(
      onPressed: onPressed,
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
