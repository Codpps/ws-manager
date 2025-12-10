import 'dart:convert';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:http/http.dart' as http;
import 'package:open_filex/open_filex.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../core/api.dart';

class ListDocumentService {
  final String baseUrl = Api.baseUrl;

  // Local Notifications
  late FlutterLocalNotificationsPlugin _localNotifications;

  ListDocumentService() {
    _initLocalNotifications();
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

    await _localNotifications.initialize(initializationSettings);
  }

  // 📱 Tampilkan Local Notification - PUBLIC METHOD
  Future<void> showLocalNotification(String title, String body) async {
    const AndroidNotificationDetails androidDetails =
        AndroidNotificationDetails(
      'document_channel',
      'Document Notifications',
      channelDescription: 'Channel untuk notifikasi dokumen',
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails();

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

  // Konfigurasi label dan endpoint
  final Map<String, Map<String, String>> _config = {
    'SalesOrder': {
      'endpoint': 'ApiSalesOrder',
      'filterField': 'Status_Quotation',
      'transaction': 'SalesOrder',
    },
    'PurchaseOrder': {
      'endpoint': 'ApiPurchaseOrder',
      'filterField': 'status_PurchaseOrder',
      'transaction': 'PurchaseOrder',
    },
    'PurchaseOrderCustomer': {
      'endpoint': 'ApiPurchaseOrderCustomer',
      'filterField': 'status_PO',
      'transaction': 'PurchaseOrderCustomer',
    },
    'SalesInvoice': {
      'endpoint': 'ApiSalesInvoice',
      'filterField': 'status_Invoice',
      'transaction': 'SalesInvoice',
    },
    'Reimbursement': {
      'endpoint': 'ApiReimbursement',
      'filterField': 'Status',
      'transaction': 'Reimbursement',
    },
    'Payment': {
      'endpoint': 'ApiPayment',
      'filterField': 'Status',
      'transaction': 'Payment',
    },
  };

  // Ambil token pengguna
  Future<String?> _getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('token');
  }

  // Meminta izin penyimpanan
  Future<bool> requestStoragePermission(BuildContext context) async {
    try {
      PermissionStatus status;

      if (Platform.isAndroid) {
        if (await _isAndroid13OrHigher()) return true;

        if (await _isAndroid11OrHigher()) {
          status = await Permission.manageExternalStorage.status;
          if (status.isDenied) {
            status = await Permission.manageExternalStorage.request();
          }
          if (status.isPermanentlyDenied) {
            openAppSettings();
            return false;
          }
          return status.isGranted;
        }

        status = await Permission.storage.status;
        if (status.isDenied) {
          status = await Permission.storage.request();
        }
        if (status.isPermanentlyDenied) {
          openAppSettings();
          return false;
        }
        return status.isGranted;
      } else if (Platform.isIOS) {
        status = await Permission.photos.status;
        if (status.isDenied) {
          status = await Permission.photos.request();
        }
        return status.isGranted;
      }
      return false;
    } catch (_) {
      return false;
    }
  }

  // Mock helper (dapat diganti dengan device_info_plus untuk versi real)
  Future<bool> _isAndroid11OrHigher() async => Platform.isAndroid;
  Future<bool> _isAndroid13OrHigher() async => false;

  // Mengambil daftar dokumen
  Future<Map<String, dynamic>?> fetchDocuments({
    required String label,
    required String status,
  }) async {
    try {
      final config = _config[label];
      if (config == null) {
        print(
            '❌ CONFIG ERROR: Label "$label" tidak ditemukan dalam konfigurasi');
        return null;
      }

      final endpoint = config['endpoint'];
      final filterField = config['filterField'];
      final token = await _getToken();

      final url =
          '$baseUrl/api/ADMIN/$endpoint/v1/FGet${label}All?filters=$filterField==$status';

      print('📡 FETCH DOCUMENTS REQUEST:');
      print('   URL: $url');
      print('   Label: $label');
      print('   Status: $status');
      print('   Token: ${token != null ? "✓ Tersedia" : "✗ Tidak tersedia"}');

      final response = await http.get(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
        },
      );

      print('📡 FETCH DOCUMENTS RESPONSE:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Headers: ${response.headers}');

      if (response.statusCode == 200) {
        final responseData = json.decode(response.body);

        print('✅ FETCH DOCUMENTS SUCCESS:');
        print('   Data Type: ${responseData.runtimeType}');
        print(
            '   Data Length: ${responseData is List ? responseData.length : "N/A"}');
        print(
            '   Data Keys: ${responseData is Map ? responseData.keys.join(", ") : "N/A"}');

        // Print detail response jika tersedia
        if (responseData is Map) {
          if (responseData.containsKey('success')) {
            print('   Success: ${responseData['success']}');
          }
          if (responseData.containsKey('message')) {
            print('   Message: ${responseData['message']}');
          }
          if (responseData.containsKey('status')) {
            print('   Status: ${responseData['status']}');
          }
          if (responseData.containsKey('data')) {
            final data = responseData['data'];
            print('   Data Type: ${data.runtimeType}');
            if (data is List) {
              print('   Data Count: ${data.length}');
            }
          }
        }

        return responseData;
      } else {
        print('❌ FETCH DOCUMENTS ERROR:');
        print('   Status Code: ${response.statusCode}');
        print('   Response Body: ${response.body}');
      }

      return null;
    } catch (e) {
      print('❌ FETCH DOCUMENTS EXCEPTION:');
      print('   Error: $e');
      return null;
    }
  }

  // Mengirim aksi approve/reject/revise
  Future<Map<String, dynamic>?> _postAction({
    required String label,
    required String action,
    required Map<String, dynamic> body,
    required BuildContext context,
  }) async {
    try {
      final config = _config[label];
      if (config == null) {
        print('❌ ACTION CONFIG ERROR: Label "$label" tidak ditemukan');
        return null;
      }

      final endpoint = config['endpoint'];
      final transaction = config['transaction'];
      final token = await _getToken();

      final url = '$baseUrl/api/ADMIN/$endpoint/v1/FPost${transaction}$action';

      print('📡 ACTION REQUEST:');
      print('   URL: $url');
      print('   Label: $label');
      print('   Action: $action');
      print('   Body: $body');
      print('   Token: ${token != null ? "✓ Tersedia" : "✗ Tidak tersedia"}');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(body),
      );

      print('📡 ACTION RESPONSE:');
      print('   Status Code: ${response.statusCode}');
      print('   Response Headers: ${response.headers}');

      final result =
          response.statusCode == 200 ? json.decode(response.body) : null;

      if (result != null) {
        print('✅ ACTION RESULT:');
        print('   Result Type: ${result.runtimeType}');
        print('   Result: $result');

        if (result.containsKey('success')) {
          print('   Success: ${result['success']}');
        }
        if (result.containsKey('message')) {
          print('   Message: ${result['message']}');
        }
        if (result.containsKey('status')) {
          print('   Status: ${result['status']}');
        }
        if (result.containsKey('data')) {
          print('   Data: ${result['data']}');
        }

        // Tampilkan notifikasi lokal hanya jika berhasil
        if (result['success'] == true) {
          await _showActionNotification(label, action);
        }
      } else {
        print('❌ ACTION ERROR:');
        print('   Status Code: ${response.statusCode}');
        print('   Response Body: ${response.body}');
      }

      return result;
    } catch (e) {
      print('❌ ACTION EXCEPTION:');
      print('   Error: $e');
      // Tidak menampilkan notifikasi jika gagal
      return null;
    }
  }

  // 🔔 Tampilkan notifikasi untuk aksi approve/reject/revise yang berhasil
  Future<void> _showActionNotification(String label, String action) async {
    String title = '';
    String body = '';

    switch (action) {
      case 'Approve':
        title = '✅ $label Disetujui';
        body = 'Dokumen $label berhasil disetujui';
        break;
      case 'Reject':
        title = '❌ $label Ditolak';
        body = 'Dokumen $label berhasil ditolak';
        break;
      case 'Revise':
        title = '📝 $label Revisi';
        body = 'Dokumen $label berhasil direvisi';
        break;
      default:
        return; // Tidak menampilkan notifikasi untuk action lain
    }

    await showLocalNotification(title, body);
  }

  Future<Map<String, dynamic>?> approveDocument({
    required String label,
    required String id,
    required BuildContext context,
  }) =>
      _postAction(
        label: label,
        action: 'Approve',
        body: {'id': id},
        context: context,
      );

  Future<Map<String, dynamic>?> rejectDocument({
    required String label,
    required String id,
    required String ketReject,
    required BuildContext context,
  }) =>
      _postAction(
        label: label,
        action: 'Reject',
        body: {'id': id, 'ket_reject': ketReject},
        context: context,
      );

  Future<Map<String, dynamic>?> reviseDocument({
    required String label,
    required String id,
    required String ketRevise,
    required BuildContext context,
  }) =>
      _postAction(
        label: label,
        action: 'Revise',
        body: {'id': id, 'ket_revise': ketRevise},
        context: context,
      );

  // Generate PDF dari server
  Future<Map<String, dynamic>?> generatePDF({
    required String label,
    required String id,
  }) async {
    try {
      final config = _config[label];
      if (config == null) {
        print('❌ PDF CONFIG ERROR: Label "$label" tidak ditemukan');
        return null;
      }

      final endpoint = config['endpoint'];
      final url = '$baseUrl/api/ADMIN/$endpoint/v1/FPost${label}GeneratePDF';
      final token = await _getToken();

      print('📡 GENERATE PDF REQUEST:');
      print('   URL: $url');
      print('   Label: $label');
      print('   ID: $id');
      print('   Token: ${token != null ? "✓ Tersedia" : "✗ Tidak tersedia"}');

      final response = await http.post(
        Uri.parse(url),
        headers: {
          'Authorization': 'Bearer $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'id': id}),
      );

      print('📡 GENERATE PDF RESPONSE:');
      print('   Status Code: ${response.statusCode}');
      print('   Content-Type: ${response.headers['content-type']}');
      print('   Content-Length: ${response.headers['content-length']}');

      if (response.statusCode != 200) {
        print('❌ GENERATE PDF ERROR:');
        print('   Status Code: ${response.statusCode}');
        print('   Response Body: ${response.body}');
        return null;
      }

      final contentType = response.headers['content-type'] ?? '';
      if (contentType.contains('application/pdf')) {
        print('✅ GENERATE PDF SUCCESS: Received PDF file');
        final tempDir = await getTemporaryDirectory();
        final filePath = '${tempDir.path}/${label}_.pdf';
        final file = File(filePath);
        await file.writeAsBytes(response.bodyBytes);

        print('   PDF Saved to: $filePath');
        print('   File Size: ${file.lengthSync()} bytes');

        return {
          'filePath': filePath,
          'success': true,
          'message': 'PDF generated successfully'
        };
      }

      // Jika response bukan PDF, coba parse sebagai JSON
      try {
        final jsonResponse = json.decode(response.body);
        print('✅ GENERATE PDF JSON RESPONSE:');
        print('   Response: $jsonResponse');

        if (jsonResponse is Map) {
          if (jsonResponse.containsKey('success')) {
            print('   Success: ${jsonResponse['success']}');
          }
          if (jsonResponse.containsKey('message')) {
            print('   Message: ${jsonResponse['message']}');
          }
          if (jsonResponse.containsKey('status')) {
            print('   Status: ${jsonResponse['status']}');
          }
          if (jsonResponse.containsKey('fileUrl')) {
            print('   File URL: ${jsonResponse['fileUrl']}');
          }
        }

        return jsonResponse;
      } catch (e) {
        print('❌ GENERATE PDF PARSE ERROR:');
        print('   Error parsing JSON: $e');
        print('   Response Body: ${response.body}');
        return {'success': false, 'message': 'Failed to parse response'};
      }
    } catch (e) {
      print('❌ GENERATE PDF EXCEPTION:');
      print('   Error: $e');
      return null;
    }
  }

  // Download dan simpan file PDF
  Future<String?> downloadAndSavePDF({
    required BuildContext context,
    required String label,
    required String id,
  }) async {
    try {
      print('📥 DOWNLOAD PDF PROCESS STARTED:');
      print('   Label: $label');
      print('   ID: $id');

      if (!await requestStoragePermission(context)) {
        print('❌ DOWNLOAD PDF ERROR: Storage permission denied');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Izin penyimpanan ditolak.'),
            backgroundColor: Colors.red,
          ),
        );
        return null;
      }

      print('✅ DOWNLOAD PDF: Storage permission granted');

      final result = await generatePDF(label: label, id: id);
      if (result == null) {
        print('❌ DOWNLOAD PDF ERROR: Generate PDF returned null');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Gagal membuat file PDF.')),
        );
        return null;
      }

      print('✅ DOWNLOAD PDF: Generate PDF result received');
      print('   Result: $result');

      if (result['filePath'] != null) {
        final file = File(result['filePath']);
        final dir = Directory('/storage/emulated/0/Download');
        if (!await dir.exists()) {
          await dir.create(recursive: true);
          print('✅ DOWNLOAD PDF: Download directory created');
        }

        final newPath = '${dir.path}/PDF_${label}_$id.pdf';
        await file.copy(newPath);

        print('✅ DOWNLOAD PDF SUCCESS:');
        print('   Original Path: ${result['filePath']}');
        print('   New Path: $newPath');
        print('   File Size: ${File(newPath).lengthSync()} bytes');

        // Tampilkan notifikasi untuk download berhasil
        await showLocalNotification(
          '📄 Download Berhasil',
          'File $label berhasil diunduh',
        );

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('File PDF disimpan di: $newPath'),
            backgroundColor: Colors.green,
            action: SnackBarAction(
              label: 'Buka',
              textColor: Colors.white,
              onPressed: () => OpenFilex.open(newPath),
            ),
          ),
        );
        return newPath;
      }

      final pdfUrl = result['fileUrl'] ?? result['url'] ?? '';
      if (pdfUrl.isEmpty) {
        print('❌ DOWNLOAD PDF ERROR: No PDF URL found in result');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('URL file PDF tidak ditemukan.')),
        );
        return null;
      }

      print('✅ DOWNLOAD PDF: PDF URL found: $pdfUrl');

      final dir = Directory('/storage/emulated/0/Download');
      final filePath = '${dir.path}/PDF_${label}_$id.pdf';

      final dio = Dio();
      final token = await _getToken();

      print('📥 DOWNLOAD PDF: Starting download from URL...');
      print('   Download URL: $pdfUrl');
      print('   Save Path: $filePath');

      await dio.download(
        pdfUrl,
        filePath,
        options: Options(headers: {'Authorization': 'Bearer $token'}),
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final percentage = (received / total * 100).toStringAsFixed(2);
            print(
                '   Download Progress: $percentage% ($received/$total bytes)');
          }
        },
      );

      print('✅ DOWNLOAD PDF SUCCESS:');
      print('   File Saved: $filePath');
      print('   File Size: ${File(filePath).lengthSync()} bytes');

      // Tampilkan notifikasi untuk download berhasil
      await showLocalNotification(
        '📄 Download Berhasil',
        'File $label berhasil diunduh',
      );

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('File PDF disimpan di: ${dir.path}'),
          backgroundColor: Colors.green,
          action: SnackBarAction(
            label: 'Buka',
            textColor: Colors.white,
            onPressed: () => OpenFilex.open(filePath),
          ),
        ),
      );
      return filePath;
    } catch (e) {
      print('❌ DOWNLOAD PDF EXCEPTION:');
      print('   Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal mengunduh file PDF: $e')),
      );
      return null;
    }
  }

  // Membuka file PDF lokal
  Future<void> openPDF(BuildContext context, String label, String id) async {
    try {
      print('📖 OPEN PDF:');
      print('   Label: $label');
      print('   ID: $id');

      final dir = Directory('/storage/emulated/0/Download');
      final files = dir.listSync();
      final file = files.firstWhere(
        (f) => f is File && f.path.contains('PDF_${label}_$id'),
        orElse: () => File(''),
      );

      if (file is File && await file.exists()) {
        print('✅ OPEN PDF: File found at ${file.path}');
        print('   File Size: ${file.lengthSync()} bytes');
        await OpenFilex.open(file.path);
      } else {
        print('❌ OPEN PDF: File not found');
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('File PDF belum diunduh.')),
        );
      }
    } catch (e) {
      print('❌ OPEN PDF EXCEPTION:');
      print('   Error: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal membuka file PDF: $e')),
      );
    }
  }

  // Mengecek apakah file PDF lokal sudah ada
  Future<bool> isPDFExists(String label, String id) async {
    final dir = Directory('/storage/emulated/0/Download');
    final files = dir.listSync();
    for (var f in files) {
      if (f is File && f.path.contains('PDF_${label}_$id')) {
        print('✅ PDF EXISTS: File found at ${f.path}');
        return true;
      }
    }
    print('❌ PDF EXISTS: File not found for $label $id');
    return false;
  }
}
