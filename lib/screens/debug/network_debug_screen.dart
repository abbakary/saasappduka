import 'package:flutter/material.dart';
import '../services/auth_service.dart';
import '../../utils/debug_helper.dart';
import '../../utils/network_config.dart';

class NetworkDebugScreen extends StatefulWidget {
  const NetworkDebugScreen({Key? key}) : super(key: key);

  @override
  State<NetworkDebugScreen> createState() => _NetworkDebugScreenState();
}

class _NetworkDebugScreenState extends State<NetworkDebugScreen> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final AuthService _authService = AuthService();
  String _debugOutput = '';
  bool _isLoading = false;

  void _addDebugOutput(String message) {
    setState(() {
      _debugOutput += '${DateTime.now().toString().substring(11, 19)}: $message\n';
    });
  }

  Future<void> _testConnection() async {
    setState(() {
      _debugOutput = '';
      _isLoading = true;
    });

    _addDebugOutput('🔍 Starting network diagnostics...');
    
    // Log device info
    await DebugHelper.logDeviceInfo();
    _addDebugOutput('📱 Device info logged to console');

    // Test basic connection
    _addDebugOutput('🌐 Testing basic connection...');
    try {
      await NetworkConfig.testConnection();
      _addDebugOutput('✅ Basic connection successful');
    } catch (e) {
      _addDebugOutput('❌ Basic connection failed: $e');
    }

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _testLogin() async {
    if (_emailController.text.isEmpty || _passwordController.text.isEmpty) {
      _addDebugOutput('⚠️ Please enter email and password');
      return;
    }

    setState(() {
      _isLoading = true;
    });

    _addDebugOutput('🔐 Testing login with: ${_emailController.text}');

    try {
      final result = await _authService.login(_emailController.text, _passwordController.text);
      if (result != null) {
        _addDebugOutput('✅ Login successful!');
        _addDebugOutput('📥 Response: $result');
      } else {
        _addDebugOutput('❌ Login failed: No response data');
      }
    } catch (e) {
      _addDebugOutput('❌ Login error: $e');
    }

    setState(() {
      _isLoading = false;
    });
  }

  void _clearOutput() {
    setState(() {
      _debugOutput = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Network Debug'),
        actions: [
          IconButton(
            icon: const Icon(Icons.clear),
            onPressed: _clearOutput,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ElevatedButton(
                      onPressed: _isLoading ? null : _testConnection,
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : const Text('Test Connection'),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _emailController,
                      decoration: const InputDecoration(
                        labelText: 'Email',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _passwordController,
                      decoration: const InputDecoration(
                        labelText: 'Password',
                        border: OutlineInputBorder(),
                      ),
                      obscureText: true,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _testLogin,
                      child: _isLoading
                          ? const CircularProgressIndicator()
                          : const Text('Test Login'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Debug Output:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.grey),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _debugOutput.isEmpty ? 'No debug output yet...' : _debugOutput,
                    style: const TextStyle(fontFamily: 'monospace'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
