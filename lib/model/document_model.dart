// Document Response Class
class DocumentResponse {
  final bool success;
  final String message;
  final List<Document> data;

  DocumentResponse({
    required this.success,
    required this.message,
    required this.data,
  });

  factory DocumentResponse.fromJson(Map<String, dynamic> json) {
    return DocumentResponse(
      success: json['success'] ?? false,
      message: json['message'] ?? '',
      data: (json['data'] as List<dynamic>?)
              ?.map((e) => Document.fromJson(e))
              .toList() ??
          [],
    );
  }
}

// Document Class with toJson method
class Document {
  final String id;
  final String no;
  final String customer;
  final String date;
  final String expiredDate;
  final String quotationTo;
  final String periode;
  final String periodeTo;
  final String phone;
  final String paymentTo;
  final String website;
  final String npwp;
  final String terms;
  final String email;
  final String signature;
  final String userInput;
  final String userEdit;
  final String createdTime;
  final String lastEdit;
  final String statusQuotation;
  final String statusApproved;
  final String? userApproved;
  final String? userReject;
  final String approvedTime;
  final String? ketReject;
  final String isActive;
  final String? userRevise;
  final String? ketRevise;
  final String cancelledTime;
  final String? ketCancelled;
  final String timeReject;
  final String timeRevise;
  final String total;
  final double? subTotal;
  final double? asuransiTotal;
  final double? asuransiTotalItems;
  final double? asuransiTambahan;
  final double? discountTotal;
  final double? discountTotalItems;
  final double? discountTambahanRupiah;
  final String discountTambahanPercent;
  final String? pphPercent;
  final double? pphAmount;
  final String? ppnPercent;
  final double? ppnAmount;
  final double? ongkosKirim;
  final String formulaId;
  final String formatRupiah;
  final String roundingSelect;
  final String decimalSelect;

  Document({
    required this.id,
    required this.no,
    required this.customer,
    required this.date,
    required this.expiredDate,
    required this.quotationTo,
    required this.periode,
    required this.periodeTo,
    required this.phone,
    required this.paymentTo,
    required this.website,
    required this.npwp,
    required this.terms,
    required this.email,
    required this.signature,
    required this.userInput,
    required this.userEdit,
    required this.createdTime,
    required this.lastEdit,
    required this.statusQuotation,
    required this.statusApproved,
    required this.userApproved,
    required this.userReject,
    required this.approvedTime,
    required this.ketReject,
    required this.isActive,
    required this.userRevise,
    required this.ketRevise,
    required this.cancelledTime,
    required this.ketCancelled,
    required this.timeReject,
    required this.timeRevise,
    required this.total,
    required this.subTotal,
    required this.asuransiTotal,
    required this.asuransiTotalItems,
    required this.asuransiTambahan,
    required this.discountTotal,
    required this.discountTotalItems,
    required this.discountTambahanRupiah,
    required this.discountTambahanPercent,
    required this.pphPercent,
    required this.pphAmount,
    required this.ppnPercent,
    required this.ppnAmount,
    required this.ongkosKirim,
    required this.formulaId,
    required this.formatRupiah,
    required this.roundingSelect,
    required this.decimalSelect,
  });

  factory Document.fromJson(Map<String, dynamic> json) {
    return Document(
      id: json['id'] ?? '',
      no: json['no'] ?? '',
      customer: json['customer'] ?? '',
      date: json['date'] ?? '',
      expiredDate: json['expired_Date'] ?? '',
      quotationTo: json['quotation_To'] ?? '',
      periode: json['periode'] ?? '',
      periodeTo: json['periode_To'] ?? '',
      phone: json['phone'] ?? '',
      paymentTo: json['payment_To'] ?? '',
      website: json['website'] ?? '',
      npwp: json['npwp'] ?? '',
      terms: json['terms'] ?? '',
      email: json['email'] ?? '',
      signature: json['signature'] ?? '',
      userInput: json['userInput'] ?? '',
      userEdit: json['userEdit'] ?? '',
      createdTime: json['created_Time'] ?? '',
      lastEdit: json['lastEdit'] ?? '',
      statusQuotation: json['status_Quotation'] ?? '',
      statusApproved: json['status_Approved'] ?? '',
      userApproved: json['user_Approved'],
      userReject: json['user_reject'],
      approvedTime: json['approved_time'] ?? '',
      ketReject: json['ket_reject'],
      isActive: json['isActive'] ?? '',
      userRevise: json['user_Revise'],
      ketRevise: json['ket_revise'],
      cancelledTime: json['cancelled_Time'] ?? '',
      ketCancelled: json['ket_cancelled'],
      timeReject: json['time_Reject'] ?? '',
      timeRevise: json['time_Revise'] ?? '',
      total: json['total'] ?? '',
      subTotal: (json['sub_Total'] is num) ? json['sub_Total'].toDouble() : null,
      asuransiTotal: (json['asuransiTotal'] is num)
          ? json['asuransiTotal'].toDouble()
          : null,
      asuransiTotalItems: (json['asuransiTotalItems'] is num)
          ? json['asuransiTotalItems'].toDouble()
          : null,
      asuransiTambahan: (json['asuransiTambahan'] is num)
          ? json['asuransiTambahan'].toDouble()
          : null,
      discountTotal: (json['discountTotal'] is num)
          ? json['discountTotal'].toDouble()
          : null,
      discountTotalItems: (json['discountTotalItems'] is num)
          ? json['discountTotalItems'].toDouble()
          : null,
      discountTambahanRupiah: (json['discountTambahanRupiah'] is num)
          ? json['discountTambahanRupiah'].toDouble()
          : null,
      discountTambahanPercent: json['discountTambahanPercent'] ?? '0',
      pphPercent: json['pphPercent'],
      pphAmount:
          (json['pphAmount'] is num) ? json['pphAmount'].toDouble() : null,
      ppnPercent: json['ppnPercent'],
      ppnAmount:
          (json['ppnAmount'] is num) ? json['ppnAmount'].toDouble() : null,
      ongkosKirim:
          (json['ongkosKirim'] is num) ? json['ongkosKirim'].toDouble() : null,
      formulaId: json['formulaId'] ?? '',
      formatRupiah: json['formatRupiah'] ?? '',
      roundingSelect: json['roundingSelect'] ?? '',
      decimalSelect: json['decimalSelect'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'no': no,
      'customer': customer,
      'date': date,
      'expired_Date': expiredDate,
      'quotation_To': quotationTo,
      'periode': periode,
      'periode_To': periodeTo,
      'phone': phone,
      'payment_To': paymentTo,
      'website': website,
      'npwp': npwp,
      'terms': terms,
      'email': email,
      'signature': signature,
      'userInput': userInput,
      'userEdit': userEdit,
      'created_Time': createdTime,
      'lastEdit': lastEdit,
      'status_Quotation': statusQuotation,
      'status_Approved': statusApproved,
      'user_Approved': userApproved,
      'user_reject': userReject,
      'approved_time': approvedTime,
      'ket_reject': ketReject,
      'isActive': isActive,
      'user_Revise': userRevise,
      'ket_revise': ketRevise,
      'cancelled_Time': cancelledTime,
      'ket_cancelled': ketCancelled,
      'time_Reject': timeReject,
      'time_Revise': timeRevise,
      'total': total,
      'sub_Total': subTotal,
      'asuransiTotal': asuransiTotal,
      'asuransiTotalItems': asuransiTotalItems,
      'asuransiTambahan': asuransiTambahan,
      'discountTotal': discountTotal,
      'discountTotalItems': discountTotalItems,
      'discountTambahanRupiah': discountTambahanRupiah,
      'discountTambahanPercent': discountTambahanPercent,
      'pphPercent': pphPercent,
      'pphAmount': pphAmount,
      'ppnPercent': ppnPercent,
      'ppnAmount': ppnAmount,
      'ongkosKirim': ongkosKirim,
      'formulaId': formulaId,
      'formatRupiah': formatRupiah,
      'roundingSelect': roundingSelect,
      'decimalSelect': decimalSelect,
    };
  }
}