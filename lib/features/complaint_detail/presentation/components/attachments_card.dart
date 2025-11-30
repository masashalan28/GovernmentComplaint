import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:http/http.dart' as http;
import 'dart:typed_data';
import 'package:governmentcomplaint/features/complaint_detail/data/models/complaint.dart';
import '../../../../constants/api_config.dart';

class AttachmentsCard extends StatefulWidget {
  final Complaint complaint;

  const AttachmentsCard({super.key, required this.complaint});

  @override
  State<AttachmentsCard> createState() => _AttachmentsCardState();
}

class _AttachmentsCardState extends State<AttachmentsCard> {
  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('المرفقات',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            if (widget.complaint.attachments.isEmpty)
              const Text('لا توجد مرفقات'),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: widget.complaint.attachments.map((url) {
                return _buildAttachmentItem(context, url);
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  //معالجة حسب نوع الملف
  Widget _buildAttachmentItem(BuildContext context, String url) {
    // التحقق من نوع الملف بناءً على extension
    final lowerUrl = url.toLowerCase();
    // التحقق من extension في نهاية URL أو في query parameters
    final urlWithoutQuery = lowerUrl.split('?').first;
    final isImage = urlWithoutQuery.endsWith('.jpg') ||
        urlWithoutQuery.endsWith('.jpeg') ||
        urlWithoutQuery.endsWith('.png') ||
        urlWithoutQuery.endsWith('.gif') ||
        urlWithoutQuery.endsWith('.webp');
    final isPdf = urlWithoutQuery.endsWith('.pdf');
    final isWord =
        urlWithoutQuery.endsWith('.doc') || urlWithoutQuery.endsWith('.docx');
    final isExcel =
        urlWithoutQuery.endsWith('.xls') || urlWithoutQuery.endsWith('.xlsx');

    if (isImage) {
      // عرض الصورة
      return InkWell(
        onTap: () {
          _showImageDialog(context, url);
        },
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: _buildNetworkImageWithAuth(
            url,
            width: 90,
            height: 90,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    // PDF File
    else if (isPdf) {
      return SizedBox(
        width: 120,
        child: Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.picture_as_pdf, size: 48, color: Colors.red),
                const SizedBox(height: 6),
                const Text('ملف PDF',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _openFile(context, url),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('فتح'),
                  style: ElevatedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Word File
    else if (isWord) {
      return SizedBox(
        width: 120,
        child: Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.description, size: 48, color: Colors.blue),
                const SizedBox(height: 6),
                const Text('ملف Word',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _openFile(context, url),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('فتح'),
                  style: ElevatedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // Excel File
    else if (isExcel) {
      return SizedBox(
        width: 120,
        child: Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.table_chart, size: 48, color: Colors.green),
                const SizedBox(height: 6),
                const Text('ملف Excel',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _openFile(context, url),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('فتح'),
                  style: ElevatedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    // ملفات غير معروفة
    else {
      return SizedBox(
        width: 120,
        child: Card(
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(8.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.attach_file, size: 48, color: Colors.grey),
                const SizedBox(height: 6),
                const Text('ملف مرفق',
                    style:
                        TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ElevatedButton.icon(
                  onPressed: () => _openFile(context, url),
                  icon: const Icon(Icons.open_in_new, size: 16),
                  label: const Text('فتح'),
                  style: ElevatedButton.styleFrom(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }
  }

  /// بناء headers للمصادقة
  Map<String, String> _getAuthHeaders() {
    final headers = <String, String>{
      'Accept': 'image/*',
    };
    if (ApiConfig.authToken != null) {
      headers['Authorization'] = 'Bearer ${ApiConfig.authToken}';
    }
    return headers;
  }

  /// بناء URL مع token في query parameter (إذا كان API يدعم ذلك)
  String _buildImageUrlWithToken(String url) {
    if (ApiConfig.authToken == null) return url;

    try {
      final uri = Uri.parse(url);
      return uri.replace(queryParameters: {
        ...uri.queryParameters,
        'token': ApiConfig.authToken!,
      }).toString();
    } catch (e) {
      return url;
    }
  }

  /// بناء صورة مع headers للمصادقة
  Widget _buildNetworkImageWithAuth(
    String url, {
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    // محاولة استخدام Image.network مباشرة (يعمل في Mobile)
    // في Web قد نحتاج إلى token في query parameter
    final imageUrl = _buildImageUrlWithToken(url);

    return Image.network(
      imageUrl,
      width: width,
      height: height,
      fit: fit,
      headers: _getAuthHeaders(),
      errorBuilder: (context, error, stackTrace) {
        // إذا فشل، نجرب URL الأصلي بدون token
        return Image.network(
          url,
          width: width,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              width: width,
              height: height,
              color: Colors.grey.shade200,
              child: const Icon(Icons.broken_image, size: 32),
            );
          },
          loadingBuilder: (context, child, loadingProgress) {
            if (loadingProgress == null) return child;
            return Container(
              width: width,
              height: height,
              color: Colors.grey.shade100,
              child: const Center(child: CircularProgressIndicator()),
            );
          },
        );
      },
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;
        return Container(
          width: width,
          height: height,
          color: Colors.grey.shade100,
          child: const Center(child: CircularProgressIndicator()),
        );
      },
    );
  }

  /// تحميل الصورة مع headers للمصادقة (للـ dialog)
  Future<Uint8List?> _loadImageWithAuth(String url) async {
    print('🖼️ Attempting to load image from: $url');

    // محاولة تحميل الصورة من URL الأساسي
    Uint8List? imageData = await _tryLoadImage(url);

    if (imageData != null) {
      return imageData;
    }

    // إذا فشل، نجرب URLs بديلة
    // استخراج file_path من URL الحالي
    try {
      final uri = Uri.parse(url);
      final pathSegments = uri.pathSegments;

      if (pathSegments.length >= 2) {
        // استخراج file_path (مثل: complaints/file.jpg)
        final filePath =
            pathSegments.sublist(pathSegments.length - 2).join('/');
        print('🔄 Trying alternative URLs for file path: $filePath');

        final alternativeUrls =
            ApiConfig.buildAlternativeAttachmentUrls(filePath);

        // محاولة كل URL بديل
        for (final altUrl in alternativeUrls) {
          if (altUrl == url) continue; // تخطي URL الذي جربناه بالفعل
          print('🔄 Trying alternative URL: $altUrl');
          imageData = await _tryLoadImage(altUrl);
          if (imageData != null) {
            print('✅ Image loaded from alternative URL: $altUrl');
            return imageData;
          }
        }
      }
    } catch (e) {
      print('❌ Error extracting file path: $e');
    }

    print('❌ Failed to load image from all URLs');
    return null;
  }

  /// محاولة تحميل الصورة من URL معين
  Future<Uint8List?> _tryLoadImage(String url) async {
    try {
      final uri = Uri.parse(url);
      final headers = _getAuthHeaders();

      // محاولة مع headers
      var response = await http.get(uri, headers: headers).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode == 200) {
        print('✅ Image loaded successfully from: $url');
        return response.bodyBytes;
      }

      print('⚠️ Failed with headers (${response.statusCode}): $url');

      // إذا فشل مع headers، نجرب بدون headers
      response = await http.get(uri).timeout(
            const Duration(seconds: 10),
          );

      if (response.statusCode == 200) {
        print('✅ Image loaded without auth from: $url');
        return response.bodyBytes;
      }

      print('❌ Failed without headers (${response.statusCode}): $url');
      return null;
    } catch (e) {
      print('❌ Error loading image from $url: $e');
      return null;
    }
  }

  /// عرض الصورة في dialog
  void _showImageDialog(BuildContext context, String url) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        child: Stack(
          children: [
            Center(
              child: FutureBuilder<Uint8List?>(
                future: _loadImageWithAuth(url),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: CircularProgressIndicator(),
                    );
                  }

                  if (snapshot.hasError || snapshot.data == null) {
                    return const Padding(
                      padding: EdgeInsets.all(16.0),
                      child: Text('فشل في تحميل الصورة'),
                    );
                  }

                  return InteractiveViewer(
                    child: Image.memory(
                      snapshot.data!,
                      fit: BoxFit.contain,
                    ),
                  );
                },
              ),
            ),
            Positioned(
              top: 8,
              right: 8,
              child: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// فتح الملف باستخدام url_launcher
  Future<void> _openFile(BuildContext context, String url) async {
    try {
      final uri = Uri.parse(url);
      if (await canLaunchUrl(uri)) {
        await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );
      } else {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('لا يمكن فتح الملف'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في فتح الملف: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}
