import 'package:signalr_core/signalr_core.dart';

class PublicNotifikasiService {
  late HubConnection _connection;
  bool _isConnected = false;
  
  Function(Map<String, dynamic>)? onNewNotifikasi;

  Future<void> initialize({required String baseUrl}) async {
    try {
      _connection = HubConnectionBuilder()
        .withUrl(
          '$baseUrl/realtime',
          HttpConnectionOptions(
            transport: HttpTransportType.webSockets,
          ),
        )
        .withAutomaticReconnect()
        .build();

      _connection.on('postgres_changes', (args) {
        if (args == null || args.isEmpty) return;

        try {
          final payload = args.first;
          final event = payload['Event'] ?? payload['event'];
          final schema = payload['Schema'] ?? payload['schema'];
          final table = payload['Table'] ?? payload['table'];
          final newData = payload['New'] ?? payload['new'];

          if (schema == 'public' && table == 'notifikasi' && (event == 'INSERT' || event == 'insert')) {
            onNewNotifikasi?.call(newData);
          }
        } catch (e) {
          print('❌ Error processing notifikasi: $e');
        }
      });

      await _connection.start();
      _isConnected = true;
      print('✅ Public Notifikasi Service Connected');
      await _subscribeToPublicNotifikasi();

    } catch (e) {
      print('❌ Failed to connect: $e');
      _isConnected = false;
    }
  }

  Future<void> _subscribeToPublicNotifikasi() async {
    try {
      await _connection.invoke('Subscribe', args: ['public', 'notifikasi']);
      print('📢 Subscribed: public:notifikasi');
    } catch (e) {
      print('❌ Gagal subscribe: $e');
    }
  }

  bool get isConnected => _isConnected;

  Future<void> disconnect() async {
    await _connection.stop();
    _isConnected = false;
  }
}