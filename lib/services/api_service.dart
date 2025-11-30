import 'dart:convert';
import 'package:http/http.dart' as http;
import '../features/complaint_detail/data/models/complaint.dart';
import '../features/complaint_detail/data/models/timeline_entry.dart';
import '../constants/api_config.dart';

class ApiService {
  static String get baseUrl => ApiConfig.baseUrl;

  static String? get authToken => ApiConfig.authToken;

  static Map<String, String> get headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        if (ApiService.authToken != null)
          'Authorization': 'Bearer ${ApiService.authToken}',
      };

  /// جلب جميع الشكاوى الخاصة بالموظف
  static Future<List<Complaint>> getAllComplaints({
    String? employeeId,
  }) async {
    try {
      Uri url = Uri.parse(baseUrl);
      if (employeeId != null) {
        url = url.replace(queryParameters: {'employee_id': employeeId});
      }

      final response = await http.get(url, headers: headers).timeout(
            Duration(seconds: ApiConfig.requestTimeout),
          );

      if (response.statusCode == 200) {
        final dynamic decodedBody = json.decode(response.body);

        List<dynamic> data;
        if (decodedBody is List) {

          data = decodedBody;
        } else if (decodedBody is Map) {
     
          data = decodedBody['data'] ??
              decodedBody['complaints'] ??
              decodedBody['results'] ??
              [];
        } else {
          data = [];
        }

        return data.map((json) => _complaintFromJson(json)).toList();
      } else if (response.statusCode == 401) {
        throw Exception('غير مصرح - يرجى التحقق من token المصادقة');
      } else if (response.statusCode == 404) {
        throw Exception('الـ API غير موجود - تحقق من عنوان URL');
      } else {
        throw Exception('فشل في جلب البيانات: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('خطأ في الاتصال: $e');
    }
  }

  /// جلب تفاصيل شكوى محددة
  static Future<Complaint> getComplaintById(String complaintId) async {
    try {
      final url = Uri.parse('$baseUrl/$complaintId');
      final response = await http.get(url, headers: headers).timeout(
            Duration(seconds: ApiConfig.requestTimeout),
          );

      if (response.statusCode == 200) {
        final dynamic decodedBody = json.decode(response.body);
        final Map<String, dynamic> complaintJson =
            _extractSingleComplaint(decodedBody);
        return _complaintFromJson(complaintJson);
      } else if (response.statusCode == 401) {
        throw Exception('غير مصرح - يرجى التحقق من token المصادقة');
      } else if (response.statusCode == 404) {
        throw Exception('الشكوى غير موجودة (404)');
      } else {
        throw Exception(
            'فشل في جلب التفاصيل: ${response.statusCode} - ${response.body}');
      }
    } on FormatException catch (e) {
      throw Exception('خطأ في تنسيق البيانات: $e');
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('خطأ في الاتصال: $e');
    }
  }

  /// تحويل JSON إلى كائن Complaint
  static Complaint _complaintFromJson(Map<String, dynamic> json) {
    // استخراج اسم المواطن من histories (أول history عادة يكون created)
    String citizenName = '';
    if (json['histories'] != null &&
        json['histories'] is List &&
        (json['histories'] as List).isNotEmpty) {
      final firstHistory = (json['histories'] as List).first;
      if (firstHistory['user'] != null) {
        final user = firstHistory['user'] as Map<String, dynamic>;
        final firstName = user['first_name'] ?? '';
        final lastName = user['last_name'] ?? '';
        citizenName = '$firstName $lastName'.trim();
      }
    }

    // استخراج اسم المنظمة
    String department = '';
    if (json['organization'] != null) {
      final org = json['organization'] as Map<String, dynamic>;
      department = org['name'] ?? '';
    }

    // استخراج المرفقات وبناء URL كامل
    List<String> attachments = [];
    if (json['attachments'] != null && json['attachments'] is List) {
      attachments = (json['attachments'] as List)
          .map((item) {
            if (item is String) {
              
              return item;
            } else if (item is Map) {
              
              final filePath =
                  item['file_path'] ?? item['path'] ?? item['url'] ?? '';
              if (filePath.isEmpty) return '';
              return ApiConfig.buildAttachmentUrl(filePath);
            }
            return '';
          })
          .where((url) => url.isNotEmpty)
          .toList()
          .cast<String>();
    }

    return Complaint(
      id: json['id']?.toString() ?? json['reference_number']?.toString() ?? '',
      title: json['title'] ?? '',
      citizenName: citizenName.isEmpty
          ? (json['user_name'] ?? 'غير معروف')
          : citizenName,
      department: department.isEmpty
          ? (json['department'] ?? json['department_name'] ?? '')
          : department,
      status: json['status'] ?? 'new',
      description: json['description'] ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : json['createdAt'] != null
              ? DateTime.parse(json['createdAt'])
              : DateTime.now(),
      attachments: attachments,
      histories: json['histories'] != null && json['histories'] is List
          ? List<Map<String, dynamic>>.from(json['histories'])
          : [],
    );
  }

  /// تحويل histories من API إلى TimelineEntry
  static List<TimelineEntry> historiesToTimeline(List<dynamic> histories) {
    return histories.map((history) {
      final historyMap = history as Map<String, dynamic>;

      // استخراج معلومات المستخدم الكاملة
      Map<String, dynamic>? userDetails;
      String actor = 'غير معروف';
      if (historyMap['user'] != null) {
        userDetails = Map<String, dynamic>.from(historyMap['user'] as Map);
        final firstName = userDetails['first_name'] ?? '';
        final lastName = userDetails['last_name'] ?? '';
        actor = '$firstName $lastName'.trim();
        if (actor.isEmpty) {
          actor = userDetails['email'] ?? 'غير معروف';
        }
      }

      // استخراج snapshots
      Map<String, dynamic>? oldSnapshot;
      Map<String, dynamic>? newSnapshot;

      if (historyMap['old_snapshot'] != null) {
        oldSnapshot =
            Map<String, dynamic>.from(historyMap['old_snapshot'] as Map);
      }
      if (historyMap['new_snapshot'] != null) {
        newSnapshot =
            Map<String, dynamic>.from(historyMap['new_snapshot'] as Map);
      }

    
      final changes = _extractChanges(oldSnapshot, newSnapshot);

      
      String action = historyMap['action'] ?? '';
      String actionText =
          _getActionText(action, historyMap, oldSnapshot, newSnapshot);

      //  note
      String? note;
      if (historyMap['note'] != null) {
        note = historyMap['note'].toString();
      } else if (newSnapshot != null) {
        note = _extractNoteFromSnapshot(newSnapshot);
      }

      return TimelineEntry(
        action: actionText,
        dateTime: historyMap['created_at'] != null
            ? DateTime.parse(historyMap['created_at'])
            : DateTime.now(),
        actor: actor,
        eventType: action,
        note: note,
        oldSnapshot: oldSnapshot,
        newSnapshot: newSnapshot,
        userDetails: userDetails,
        changes: changes.isNotEmpty ? changes : null,
      );
    }).toList();
  }

  /// تحويل action إلى  عربي
  static String _getActionText(
    String action,
    Map<String, dynamic> history,
    Map<String, dynamic>? oldSnapshot,
    Map<String, dynamic>? newSnapshot,
  ) {
    switch (action) {
      case 'created':
        return 'تم إنشاء الشكوى';
      case 'updated':
        // إذا كان هناك تغيير في status، نعرضه بشكل خاص
        if (oldSnapshot != null && newSnapshot != null) {
          final oldStatus = oldSnapshot['status'];
          final newStatus = newSnapshot['status'];
          if (oldStatus != null &&
              newStatus != null &&
              oldStatus != newStatus) {
            return 'تم تغيير الحالة من "${_getStatusLabel(oldStatus.toString())}" إلى "${_getStatusLabel(newStatus.toString())}"';
          }
        }
        return 'تم تحديث الشكوى';
      case 'status_changed':
        if (newSnapshot != null) {
          final status = newSnapshot['status'] ?? '';
          return 'تم تغيير الحالة إلى: ${_getStatusLabel(status.toString())}';
        }
        return 'تم تغيير الحالة';
      case 'transferred':
        return 'تم تحويل الشكوى';
      case 'assigned':
        return 'تم تعيين الشكوى';
      default:
        return 'تم تحديث الشكوى';
    }
  }

  /// تحويل status إلى نص عربي
  static String _getStatusLabel(String status) {
    switch (status) {
      case 'new':
        return 'جديدة';
      case 'in_progress':
        return 'قيد المعالجة';
      case 'resolved':
        return 'تم الحل';
      case 'rejected':
        return 'مرفوضة';
      case 'need_info':
        return 'بحاجة لمعلومات';
      default:
        return status;
    }
  }

  /// تنسيق التاريخ والوقت
  static String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays == 0) {
      if (difference.inHours == 0) {
        if (difference.inMinutes == 0) {
          return 'منذ لحظات';
        }
        return 'منذ ${difference.inMinutes} دقيقة';
      }
      return 'منذ ${difference.inHours} ساعة';
    } else if (difference.inDays == 1) {
      return 'أمس';
    } else if (difference.inDays < 7) {
      return 'منذ ${difference.inDays} أيام';
    }

    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}';
  }

  /// استخراج التغييرات من old_snapshot و new_snapshot
  static List<String> _extractChanges(
    Map<String, dynamic>? oldSnapshot,
    Map<String, dynamic>? newSnapshot,
  ) {
    final changes = <String>[];

    if (oldSnapshot == null && newSnapshot != null) {
      
      newSnapshot.forEach((key, value) {
        if (value != null &&
            key != 'id' &&
            key != 'created_at' &&
            key != 'updated_at') {
          changes
              .add('تم إضافة ${_getFieldLabel(key)}: ${_formatValue(value)}');
        }
      });
      return changes;
    }

    if (oldSnapshot == null || newSnapshot == null) {
      return changes;
    }

   
    final allKeys = <String>{
      ...oldSnapshot.keys,
      ...newSnapshot.keys,
    };

    for (final key in allKeys) {
      if (key == 'id' || key == 'created_at' || key == 'updated_at') {
        continue;
      }

      final oldValue = oldSnapshot[key];
      final newValue = newSnapshot[key];

      if (oldValue != newValue) {
        if (oldValue == null && newValue != null) {
          changes.add(
              'تم إضافة ${_getFieldLabel(key)}: ${_formatValue(newValue)}');
        } else if (oldValue != null && newValue == null) {
          changes
              .add('تم حذف ${_getFieldLabel(key)}: ${_formatValue(oldValue)}');
        } else {
          changes.add(
              'تم تغيير ${_getFieldLabel(key)} من "${_formatValue(oldValue)}" إلى "${_formatValue(newValue)}"');
        }
      }
    }

    return changes;
  }

  /// 
  static String _getFieldLabel(String field) {
    switch (field) {
      case 'status':
        return 'الحالة';
      case 'note':
        return 'الملاحظة';
      case 'title':
        return 'العنوان';
      case 'description':
        return 'الوصف';
      case 'organization_id':
        return 'المنظمة';
      case 'type':
        return 'النوع';
      case 'location':
        return 'الموقع';
      case 'locked_by':
        return 'محجوزة بواسطة';
      case 'locked_until':
        return 'محجوزة حتى';
      default:
        return field;
    }
  }


  static String _formatValue(dynamic value) {
    if (value == null) return 'فارغ';
    if (value is String) {
     
      if (['new', 'in_progress', 'resolved', 'rejected', 'need_info']
          .contains(value)) {
        return _getStatusLabel(value);
      }
      return value;
    }
    return value.toString();
  }


  static String? _extractNoteFromSnapshot(dynamic snapshot) {
    if (snapshot is Map) {
      return snapshot['note']?.toString();
    }
    return null;
  }

  /// تحديث حالة الشكوى
  static Future<Complaint> updateComplaintStatus({
    required String complaintId,
    required String newStatus,
    String? note,
  }) async {
    try {
 
      final url = Uri.parse('$baseUrl/$complaintId/update');

  
      final body = <String, dynamic>{
        'status': newStatus,
      };
      if (note != null && note.isNotEmpty) {
        body['note'] = note;
      }

      final response = await http
          .put(
            url,
            headers: headers,
            body: json.encode(body),
          )
          .timeout(
            Duration(seconds: ApiConfig.requestTimeout),
          );

      if (response.statusCode == 200) {
        final dynamic decodedBody = json.decode(response.body);

 
        Map<String, dynamic> complaintJson;
        if (decodedBody is Map) {
          if (decodedBody['data'] != null) {
            complaintJson = Map<String, dynamic>.from(decodedBody['data']);
          } else {
            complaintJson = Map<String, dynamic>.from(decodedBody);
          }
        } else {
          throw Exception('تنسيق الاستجابة غير متوقع');
        }

        return _complaintFromJson(complaintJson);
      } else if (response.statusCode == 401) {
        throw Exception('غير مصرح - يرجى التحقق من token المصادقة');
      } else if (response.statusCode == 404) {
        throw Exception('الشكوى غير موجودة');
      } else {
        throw Exception(
            'فشل في تحديث الحالة: ${response.statusCode} - ${response.body}');
      }
    } on FormatException catch (e) {
      throw Exception('خطأ في تنسيق البيانات: $e');
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('خطأ في الاتصال: $e');
    }
  }

  /// إضافة ملاحظة للشكوى (بدون تغيير الحالة)
  static Future<Complaint> addNoteToComplaint({
    required String complaintId,
    required String note,
    required String currentStatus,
  }) async {
    
    return updateComplaintStatus(
      complaintId: complaintId,
      newStatus: currentStatus,
      note: note,
    );
  }

  /// قفل الشكوى للمعالجة

  static Future<bool> lockComplaint(String complaintId) async {
    try {
      final url = Uri.parse('$baseUrl/$complaintId/lock');
      final response = await http
          .get(
            url,
            headers: headers,
          )
          .timeout(
            Duration(seconds: ApiConfig.requestTimeout),
          );

      if (response.statusCode == 200) {
        final dynamic decodedBody = json.decode(response.body);
        if (decodedBody is Map) {
          return decodedBody['success'] == true;
        }
        return true;
      } else if (response.statusCode == 401) {
        throw Exception('غير مصرح - يرجى التحقق من token المصادقة');
      } else if (response.statusCode == 404) {
        throw Exception('الشكوى غير موجودة');
      } else {
        throw Exception('فشل في قفل الشكوى: ${response.statusCode}');
      }
    } on FormatException catch (e) {
      throw Exception('خطأ في تنسيق البيانات: $e');
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('خطأ في الاتصال: $e');
    }
  }

  /// إلغاء قفل الشكوى

  static Future<bool> unlockComplaint(String complaintId) async {
    try {
      final url = Uri.parse('$baseUrl/$complaintId/unlock');
      final response = await http
          .get(
            url,
            headers: headers,
          )
          .timeout(
            Duration(seconds: ApiConfig.requestTimeout),
          );

      if (response.statusCode == 200) {
        final dynamic decodedBody = json.decode(response.body);
        if (decodedBody is Map) {
          return decodedBody['success'] == true;
        }
        return true;
      } else if (response.statusCode == 401) {
        throw Exception('غير مصرح - يرجى التحقق من token المصادقة');
      } else if (response.statusCode == 404) {
        throw Exception('الشكوى غير موجودة');
      } else {
        throw Exception('فشل في إلغاء قفل الشكوى: ${response.statusCode}');
      }
    } on FormatException catch (e) {
      throw Exception('خطأ في تنسيق البيانات: $e');
    } on Exception {
      rethrow;
    } catch (e) {
      throw Exception('خطأ في الاتصال: $e');
    }
  }

  static Map<String, dynamic> _extractSingleComplaint(dynamic body) {
    if (body is Map<String, dynamic>) {
      if (body['data'] is Map<String, dynamic>) {
        return Map<String, dynamic>.from(body['data'] as Map);
      }
      if (body['complaint'] is Map<String, dynamic>) {
        return Map<String, dynamic>.from(body['complaint'] as Map);
      }
      return Map<String, dynamic>.from(body);
    }
    throw Exception('تنسيق الاستجابة غير متوقع');
  }
}
