import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:signalr_core/signalr_core.dart';
import 'package:just_audio/just_audio.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class RealtimeScreen extends StatefulWidget {
  const RealtimeScreen({super.key});

  @override
  State<RealtimeScreen> createState() => _RealtimeScreenState();
}

class _RealtimeScreenState extends State<RealtimeScreen> {
  List<dynamic> satuanList = [];
  List<dynamic> notifikasiList = [];
  int unreadNotifCount = 0;
  late HubConnection _connection;
  bool _isConnected = false;
  late AudioPlayer _audioPlayer;
  
  // Local Notifications
  late FlutterLocalNotificationsPlugin _localNotifications;

  @override
  void initState() {
    super.initState();
    _audioPlayer = AudioPlayer();
    _initAudio();
    _initLocalNotifications();
    _fetchSatuan();
    _fetchNotifikasi();
    _initSignalR();
  }

  // 🔔 Inisialisasi Local Notifications
  Future<void> _initLocalNotifications() async {
    _localNotifications = FlutterLocalNotificationsPlugin();

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings iosSettings =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings =
        InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _localNotifications.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (NotificationResponse response) {
        // Handle ketika notifikasi diklik
        _showNotifikasiDialog();
      },
    );
  }

  // 📱 Tampilkan Local Notification
 // 📱 Tampilkan Local Notification dengan DEFAULT SOUND
Future<void> _showLocalNotification(String title, String body) async {
  const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
    'wisecon_channel',
    'WiseCon Notifications',
    channelDescription: 'Channel untuk notifikasi WiseCon',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
    // HAPUS line sound: RawResourceAndroidNotificationSound('notif'),
  );

  const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
    // HAPUS sound: 'notif.aiff',
  );

  const NotificationDetails details = NotificationDetails(
    android: androidDetails,
    iOS: iosDetails,
  );

  await _localNotifications.show(
    DateTime.now().millisecondsSinceEpoch.remainder(100000),
    title,
    body,
    details,
  );
}

  // 🎵 Pre-load audio
  Future<void> _initAudio() async {
    try {
      await _audioPlayer.setAsset('assets/sound/notif.mp3');
      await _audioPlayer.setVolume(1.0);
      print('✅ Audio pre-loaded');
    } catch (e) {
      print('❌ Error loading audio: $e');
    }
  }

  // 🔊 Play notification sound
  Future<void> _playNotificationSound() async {
    try {
      if (_audioPlayer.playing) {
        await _audioPlayer.stop();
      }
      await _audioPlayer.seek(Duration.zero);
      await _audioPlayer.setVolume(1.0);
      await _audioPlayer.play();
      print('🔊 Notification sound played');
    } catch (e) {
      print('❌ Error playing sound: $e');
    }
  }

  // 🔌 Inisialisasi koneksi SignalR
  Future<void> _initSignalR() async {
    _connection = HubConnectionBuilder()
        .withUrl(
          'https://webadmin.wisecon.co.id/realtime',
          HttpConnectionOptions(
            transport: HttpTransportType.webSockets,
            logging: (level, message) => print('SignalR Log: $message'),
          ),
        )
        .withAutomaticReconnect()
        .build();

    // 🔔 Dengarkan event dari backend
    _connection.on('postgres_changes', (args) {
      print('📡 RAW Data diterima: $args');

      if (args == null || args.isEmpty) return;

      try {
        final payload = args.first;
        final event = payload['Event'] ?? payload['event'] ?? payload['type'];
        final schema = payload['Schema'] ?? payload['schema'];
        final table = payload['Table'] ?? payload['table'];
        final newData = payload['New'] ?? payload['new'] ?? payload['data'];
        final oldData = payload['Old'] ?? payload['old'];

        print('Event: $event, Schema: $schema, Table: $table');

        // Handle SATUAN changes
        if ((schema == 'public' || schema == 'GENERAL') &&
            (table == 'satuan' || table == null)) {
          setState(() {
            if (event == 'INSERT' || event == 'insert') {
              final exists =
                  satuanList.any((item) => item['code'] == newData['code']);

              if (!exists) {
                satuanList.insert(0, newData);
                print('➕ Data baru: ${newData['title']}');

                _playNotificationSound();
                _showLocalNotification(
                  '✅ Satuan Baru',
                  '${newData['title']} ditambahkan',
                );
              }
            } else if (event == 'UPDATE' || event == 'update') {
              final index = satuanList.indexWhere((item) =>
                  item['code'] == (oldData?['code'] ?? newData['code']));

              if (index != -1) {
                satuanList[index] = newData;
                print('♻️ Data diupdate: ${newData['title']}');
              } else {
                satuanList.insert(0, newData);
              }

              _playNotificationSound();
              _showLocalNotification(
                '✏️ Satuan Diupdate',
                '${newData['title']} telah diupdate',
              );
            } else if (event == 'DELETE' || event == 'delete') {
              final codeToDelete = oldData?['code'] ?? newData?['code'];
              final titleToDelete =
                  oldData?['title'] ?? newData?['title'] ?? codeToDelete;
              final removed = satuanList
                  .removeWhere((item) => item['code'] == codeToDelete);
              
              _playNotificationSound();
              _showLocalNotification(
                '🗑️ Satuan Dihapus',
                '$titleToDelete telah dihapus',
              );
            }
          });
        }

        // Handle NOTIFIKASI changes
        if ((schema == 'GENERAL' || schema == 'public') &&
            table == 'notifikasi') {
          if (event == 'INSERT' || event == 'insert') {
            setState(() {
              notifikasiList.insert(0, newData);
              unreadNotifCount++;
              print('📬 Notifikasi baru: ${newData['pesan']}');
            });

            _playNotificationSound();
            _showLocalNotification(
              '📬 Notifikasi Baru',
              newData['pesan']?.toString() ?? 'Ada notifikasi baru',
            );
          } else if (event == 'UPDATE' || event == 'update') {
            setState(() {
              final index = notifikasiList
                  .indexWhere((item) => item['id'] == newData['id']);
              if (index != -1) {
                notifikasiList[index] = newData;
              }
            });
          } else if (event == 'DELETE' || event == 'delete') {
            setState(() {
              final removed = notifikasiList.removeWhere(
                  (item) => item['id'] == (oldData?['id'] ?? newData?['id']));
            });
          }
        }
      } catch (e, stackTrace) {
        print('❌ Error processing: $e');
        print('Stack: $stackTrace');
      }
    });

    _connection.onclose((error) {
      setState(() => _isConnected = false);
      print('🔴 Disconnected: $error');
    });

    _connection.onreconnecting((error) {
      print('🟡 Reconnecting...');
    });

    _connection.onreconnected((connectionId) {
      setState(() => _isConnected = true);
      print('🟢 Reconnected: $connectionId');
      _subscribeToChannels();
    });

    try {
      await _connection.start();
      setState(() => _isConnected = true);
      print('✅ SignalR Connected');
      await _subscribeToChannels();
    } catch (e) {
      print('❌ Gagal konek: $e');
      setState(() => _isConnected = false);
    }
  }

  // 🔗 Subscribe ke channels
  Future<void> _subscribeToChannels() async {
    try {
      await _connection.invoke('Subscribe', args: ['public', 'satuan']);
      print('📢 Subscribed: public:satuan');

      await _connection.invoke('Subscribe', args: ['GENERAL', 'notifikasi']);
      print('📢 Subscribed: GENERAL:notifikasi');
    } catch (e) {
      print('❌ Gagal subscribe: $e');
    }
  }

  // 🧠 Ambil data satuan
  Future<void> _fetchSatuan() async {
    const url =
        'https://webadmin.wisecon.co.id/api/SALESQUOTATION/ApiSatuan/v1/FGetSatuanAll';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true) {
          setState(() {
            satuanList = List.from(body['data']);
          });
          print('✅ Data satuan: ${satuanList.length} item');
        }
      }
    } catch (e) {
      print('⚠️ Error fetching satuan: $e');
    }
  }

  // 📬 Ambil data notifikasi
  Future<void> _fetchNotifikasi() async {
    const url =
        'https://webadmin.wisecon.co.id/api/GENERAL/ApiNotifikasi/v1/FGetTrNotifikasiAll';
    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        if (body['success'] == true) {
          setState(() {
            notifikasiList = List.from(body['data']);
            unreadNotifCount = notifikasiList
                .where((n) => n['bRead'] != true && n['bRead'] != 'Y')
                .length;
          });
          print('✅ Data notifikasi: ${notifikasiList.length} item');
          print('📊 Unread count: $unreadNotifCount');
        }
      }
    } catch (e) {
      print('⚠️ Error fetching notifikasi: $e');
    }
  }

  // 📬 Tandai notifikasi sebagai sudah dibaca
  Future<void> _markAsRead(int id) async {
    const url =
        'https://webadmin.wisecon.co.id/api/GENERAL/ApiNotifikasi/v1/FUpdateTrNotifikasi';
    
    try {
      final response = await http.post(
        Uri.parse(url),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'id': id,
          'bRead': true,
          'timeRead': DateTime.now().toIso8601String(),
        }),
      );

      if (response.statusCode == 200) {
        print('✅ Notifikasi $id ditandai sebagai dibaca');
        await _fetchNotifikasi(); // Refresh data
      }
    } catch (e) {
      print('❌ Error marking as read: $e');
    }
  }

  // 📬 Show notifikasi list
  void _showNotifikasiDialog() {
    // Tandai semua sebagai dibaca ketika dialog dibuka
    for (final notif in notifikasiList) {
      if (notif['bRead'] != true && notif['bRead'] != 'Y') {
        _markAsRead(notif['id']);
      }
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Text('Notifikasi'),
            const Spacer(),
            if (unreadNotifCount > 0)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '$unreadNotifCount',
                  style: const TextStyle(color: Colors.white, fontSize: 12),
                ),
              ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 400,
          child: notifikasiList.isEmpty
              ? const Center(child: Text('Tidak ada notifikasi'))
              : ListView.builder(
                  itemCount: notifikasiList.length,
                  itemBuilder: (context, index) {
                    final notif = notifikasiList[index];
                    final isRead = notif['bRead'] == true || notif['bRead'] == 'Y';
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isRead ? Colors.grey[100] : Colors.blue[50],
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isRead ? Colors.grey[300]! : Colors.blue[200]!,
                        ),
                      ),
                      child: ListTile(
                        leading: Icon(
                          Icons.notifications,
                          color: isRead ? Colors.grey : Colors.blue,
                        ),
                        title: Text(
                          notif['pesan']?.toString() ?? 'Notifikasi',
                          style: TextStyle(
                            fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Oleh: ${notif['userInput'] ?? '-'}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              _formatDate(notif['timeInput']),
                              style: const TextStyle(fontSize: 11),
                            ),
                          ],
                        ),
                        trailing: !isRead
                            ? Container(
                                width: 8,
                                height: 8,
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                              )
                            : null,
                      ),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  // Format tanggal
  String _formatDate(String? dateString) {
    if (dateString == null) return '-';
    try {
      final date = DateTime.parse(dateString);
      return '${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateString;
    }
  }

  @override
  void dispose() {
    _connection.stop();
    _audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Realtime Satuan'),
            const SizedBox(width: 8),
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: _isConnected ? Colors.green : Colors.red,
                shape: BoxShape.circle,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Stack(
            children: [
              IconButton(
                icon: const Icon(Icons.notifications_outlined),
                onPressed: _showNotifikasiDialog,
              ),
              if (unreadNotifCount > 0)
                Positioned(
                  right: 8,
                  top: 8,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                    constraints:
                        const BoxConstraints(minWidth: 16, minHeight: 16),
                    child: Text(
                      unreadNotifCount > 9 ? '9+' : '$unreadNotifCount',
                      style: const TextStyle(color: Colors.white, fontSize: 10),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      body: satuanList.isEmpty
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: () async {
                await _fetchSatuan();
                await _fetchNotifikasi();
              },
              child: ListView.builder(
                itemCount: satuanList.length,
                itemBuilder: (context, index) {
                  final satuan = satuanList[index];
                  return ListTile(
                    leading: CircleAvatar(
                      backgroundColor: satuan['isActive'] == 'Y'
                          ? Colors.green
                          : Colors.grey,
                      child: Text(
                        satuan['code']?.toString().substring(0, 1) ?? '',
                        style:
                            const TextStyle(color: Colors.white, fontSize: 12),
                      ),
                    ),
                    title: Text(satuan['title']?.toString() ?? '-'),
                    subtitle: Text(satuan['description']?.toString() ?? ''),
                    trailing: Text(
                      satuan['userEdit'] ?? '',
                      style: const TextStyle(fontSize: 11),
                    ),
                  );
                },
              ),
            ),
    );
  }
}