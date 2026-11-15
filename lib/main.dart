import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const SpaceSenseApp());
}

class SpaceSenseApp extends StatelessWidget {
  const SpaceSenseApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SpaceSense',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: const StorageHomePage(),
    );
  }
}

class StorageHomePage extends StatefulWidget {
  const StorageHomePage({super.key});

  @override
  State<StorageHomePage> createState() => _StorageHomePageState();
}

class _StorageHomePageState extends State<StorageHomePage> {
  static const _channel = MethodChannel('spacesense/storage');

  int? _totalBytes;
  int? _availableBytes;
  String? _error;
  bool _loading = true;

  int get _usedBytes => (_totalBytes ?? 0) - (_availableBytes ?? 0);

  double get _usedFraction =>
      _totalBytes == null || _totalBytes == 0 ? 0 : _usedBytes / _totalBytes!;

  @override
  void initState() {
    super.initState();
    _loadStorage();
  }

  Future<void> _loadStorage() async {
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final result =
          await _channel.invokeMapMethod<String, dynamic>('getStorageInfo');

      if (result == null) {
        throw PlatformException(code: 'EMPTY_RESULT');
      }

      setState(() {
        _totalBytes = (result['totalBytes'] as num).toInt();
        _availableBytes = (result['availableBytes'] as num).toInt();
        _loading = false;
      });
    } on PlatformException {
      setState(() {
        _error = 'Could not read storage information.';
        _loading = false;
      });
    } on MissingPluginException {
      setState(() {
        _error = 'Storage reading is not set up for this platform yet.';
        _loading = false;
      });
    } catch (_) {
      setState(() {
        _error = 'Something went wrong while reading storage.';
        _loading = false;
      });
    }
  }

  String _formatBytes(int bytes) {
    const units = ['B', 'KB', 'MB', 'GB', 'TB'];
    double value = bytes.toDouble();
    var unitIndex = 0;

    while (value >= 1024 && unitIndex < units.length - 1) {
      value /= 1024;
      unitIndex++;
    }

    return '${value.toStringAsFixed(unitIndex == 0 ? 0 : 1)} ${units[unitIndex]}';
  }

  @override
  Widget build(BuildContext context) {
    final isLow = _availableBytes != null &&
        _totalBytes != null &&
        _availableBytes! / _totalBytes! < 0.15;

    return Scaffold(
      appBar: AppBar(title: const Text('SpaceSense')),
      body: RefreshIndicator(
        onRefresh: _loadStorage,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              'Your phone storage',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 20),
            if (_loading)
              const Center(child: CircularProgressIndicator())
            else if (_error != null)
              Card(
                child: ListTile(
                  leading: const Icon(Icons.error_outline),
                  title: Text(_error!),
                  trailing: TextButton(
                    onPressed: _loadStorage,
                    child: const Text('Retry'),
                  ),
                ),
              )
            else ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${(_usedFraction * 100).round()}% used',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 16),
                      LinearProgressIndicator(
                        value: _usedFraction.clamp(0.0, 1.0),
                        minHeight: 12,
                        borderRadius: BorderRadius.circular(8),
                        color: isLow ? Colors.deepOrange : null,
                      ),
                      const SizedBox(height: 16),
                      Text('${_formatBytes(_usedBytes)} used'),
                      Text('${_formatBytes(_availableBytes!)} available'),
                      Text('${_formatBytes(_totalBytes!)} total'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  leading: Icon(
                    isLow ? Icons.warning_amber : Icons.check_circle_outline,
                    color: isLow ? Colors.deepOrange : Colors.green,
                  ),
                  title: Text(
                    isLow ? 'Storage is getting low' : 'Storage looks okay',
                  ),
                  subtitle: Text(
                    isLow
                        ? 'Less than 15% of storage is available.'
                        : 'We’ll let you know when space is running low.',
                  ),
                ),
              ),
            ],
            const SizedBox(height: 12),
            const Text(
              'Pull down to refresh. SpaceSense checks available storage; it does not inspect your photos or other apps.',
            ),
          ],
        ),
      ),
    );
  }
}
