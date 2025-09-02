// widgets/admin_action_buttons.dart
import 'package:flutter/material.dart';

class AdminActionButtons extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onAddArticle;
  final VoidCallback onRefresh;
  final VoidCallback? onManageUsers; // ✅ เพิ่ม callback ใหม่

  const AdminActionButtons({
    Key? key,
    required this.isLoading,
    required this.onAddArticle,
    required this.onRefresh,
    this.onManageUsers, // ✅ เพิ่มพารามิเตอร์ใหม่
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          // ✅ แถวแรก - ปุ่มหลัก
          Row(
            children: [
              // ปุ่มเพิ่มบทความ
              Expanded(
                flex: 2,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : onAddArticle,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: const Icon(Icons.add, size: 20),
                  label: const Text(
                    'ເພີ່ມບົດຄວາມໃໝ່',
                    style: TextStyle(
                      fontWeight: FontWeight.w500,
                      fontSize: 14,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // ปุ่ม Refresh
              ElevatedButton(
                onPressed: isLoading ? null : onRefresh,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.refresh, size: 18),
                          SizedBox(width: 4),
                          Text(
                            'Refresh',
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
              ),
            ],
          ),
          // ✅ แถวที่สอง - ปุ่มจัดการผู้ใช้
          if (onManageUsers != null) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: isLoading ? null : onManageUsers,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.orange,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.people, size: 20),
                label: const Text(
                  'ສະແດງຜູ້ໃຊ້',
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    fontSize: 14,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
