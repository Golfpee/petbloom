import 'package:flutter/material.dart';

class UploadProgressDialog extends StatefulWidget {
  final String title;
  final double progress;
  final bool isCompleted;
  final VoidCallback? onCancel;

  const UploadProgressDialog({
    Key? key,
    this.title = 'ກຳລັງອັບໂຫຼດຮູບພາບ...',
    required this.progress,
    this.isCompleted = false,
    this.onCancel,
  }) : super(key: key);

  @override
  State<UploadProgressDialog> createState() => _UploadProgressDialogState();

  static void show(
    BuildContext context, {
    String title = 'ກຳລັງອັບໂຫຼດຮູບພາບ...',
    double progress = 0.0,
    bool isCompleted = false,
    VoidCallback? onCancel,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => UploadProgressDialog(
        title: title,
        progress: progress,
        isCompleted: isCompleted,
        onCancel: onCancel,
      ),
    );
  }
}

class _UploadProgressDialogState extends State<UploadProgressDialog>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scaleAnimation,
      child: AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        content: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color:
                      widget.isCompleted ? Colors.green[100] : Colors.blue[100],
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  widget.isCompleted ? Icons.check_circle : Icons.cloud_upload,
                  size: 40,
                  color: widget.isCompleted ? Colors.green : Colors.blue,
                ),
              ),

              const SizedBox(height: 24),

              // Title
              Text(
                widget.isCompleted ? 'ອັບໂຫຼດສຳເລັດ!' : widget.title,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              if (!widget.isCompleted) ...[
                // Progress Bar
                Container(
                  width: double.infinity,
                  height: 8,
                  decoration: BoxDecoration(
                    color: Colors.grey[200],
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: FractionallySizedBox(
                    alignment: Alignment.centerLeft,
                    widthFactor: widget.progress,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.blue,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // Percentage Text
                Text(
                  '${(widget.progress * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),

                const SizedBox(height: 16),

                // Cancel Button
                if (widget.onCancel != null)
                  TextButton(
                    onPressed: widget.onCancel,
                    child: const Text('ຍົກເລີກ'),
                  ),
              ] else ...[
                // Success Message
                Text(
                  'ຮູບພາບໄດ້ຖືກອັບໂຫຼດສຳເລັດແລ້ວ',
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 14,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 16),

                // Close Button
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('ຕົກລົງ'),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Widget สำหรับแสดงสถิติการใช้งาน Storage
class StorageUsageWidget extends StatelessWidget {
  final int usedBytes;
  final int totalBytes;
  final int fileCount;

  const StorageUsageWidget({
    Key? key,
    required this.usedBytes,
    required this.totalBytes,
    required this.fileCount,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    double usagePercent = totalBytes > 0 ? usedBytes / totalBytes : 0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.storage,
                  color: Colors.blue[600],
                  size: 24,
                ),
                const SizedBox(width: 8),
                const Text(
                  'ການນຳໃຊ້ Storage',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Usage Bar
            Container(
              width: double.infinity,
              height: 8,
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(4),
              ),
              child: FractionallySizedBox(
                alignment: Alignment.centerLeft,
                widthFactor: usagePercent,
                child: Container(
                  decoration: BoxDecoration(
                    color: _getUsageColor(usagePercent),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 12),

            // Usage Text
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'ໃຊ້ແລ້ວ: ${_formatFileSize(usedBytes)}',
                  style: const TextStyle(fontSize: 14),
                ),
                Text(
                  'ທັງໝົດ: ${_formatFileSize(totalBytes)}',
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),

            Text(
              'ໄຟລ์ທັງໝົດ: $fileCount ໄຟລ์',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _getUsageColor(double percent) {
    if (percent > 0.9) return Colors.red;
    if (percent > 0.7) return Colors.orange;
    if (percent > 0.5) return Colors.yellow[700]!;
    return Colors.green;
  }

  String _formatFileSize(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    if (bytes < 1024 * 1024 * 1024)
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }
}
