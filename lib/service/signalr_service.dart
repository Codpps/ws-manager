import 'package:signalr_core/signalr_core.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignalRService {
  static final SignalRService _instance = SignalRService._internal();
  factory SignalRService() => _instance;
  SignalRService._internal();

  HubConnection? _hubConnection;
  String baseUrl = '';

  // Callback untuk menerima notifikasi
  Function(String, String, String)? onNotificationReceived;
  Function(String)? onConnected;
  Function(Exception?)? onError;

  // Initialize SignalR connection
  Future<void> initialize(String url) async {
    try {
      baseUrl = url;
      final token = await _getToken();
      
      _hubConnection = HubConnectionBuilder()
          .withUrl(
            '$baseUrl/realtime',
            HttpConnectionOptions(
              accessTokenFactory: () => Future.value(token),
              logging: (level, message) => print('SignalR: $message'),
            ),
          )
          .withAutomaticReconnect()
          .build();

      // Setup event handlers
      _setupEventHandlers();

      // Start connection
      await _hubConnection!.start();
      print('✅ SignalR Connected to $baseUrl/realtime');
    } catch (e) {
      print('❌ SignalR Connection Error: $e');
    }
  }

  // Setup event handlers
  void _setupEventHandlers() {
    _hubConnection?.on('ReceiveNotification', _handleNotification);
    
    _hubConnection?.onclose((error) {
      print('🔌 SignalR Disconnected: $error');
    });

    _hubConnection?.onreconnecting((error) {
      print('🔄 SignalR Reconnecting: $error');
    });

    _hubConnection?.onreconnected((connectionId) {
      print('✅ SignalR Reconnected: $connectionId');
    });
  }

  // Handle incoming notifications
  void _handleNotification(List<dynamic>? arguments) {
    if (arguments == null || arguments.length < 3) return;

    try {
      final String documentType = arguments[0].toString();
      final String action = arguments[1].toString();
      final String message = arguments[2].toString();

      print('📢 SignalR Notification Received:');
      print('   Document Type: $documentType');
      print('   Action: $action');
      print('   Message: $message');

      // Trigger callback
      onNotificationReceived?.call(documentType, action, message);
    } catch (e) {
      print('❌ Error handling notification: $e');
    }
  }

  // Send notification to all users
  Future<void> sendNotification({
    required String documentType,
    required String action,
    required String message,
  }) async {
    try {
      if (_hubConnection?.state == HubConnectionState.connected) {
        await _hubConnection!.invoke(
          'SendNotification',
          args: [documentType, action, message],
        );
        print('✅ Notification sent to all users');
      } else {
        print('❌ SignalR not connected, cannot send notification');
      }
    } catch (e) {
      print('❌ Error sending notification: $e');
    }
  }

  // Get authentication token
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Dispose connection
  Future<void> dispose() async {
    await _hubConnection?.stop();
    print('🔌 SignalR Disposed');
  }

  // Check connection status
  bool get isConnected => _hubConnection?.state == HubConnectionState.connected;

  // Get connection state
  HubConnectionState? get connectionState => _hubConnection?.state;
}