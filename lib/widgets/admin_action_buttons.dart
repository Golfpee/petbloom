import 'package:flutter/material.dart';

class AdminActionButtons extends StatelessWidget {
  final bool isLoading;
  final VoidCallback onAddArticle;
  final VoidCallback onRefresh;
  final VoidCallback onManageUsers; // ✅ เพิ่มตัวแปรเก็บค่า

  const AdminActionButtons({
    Key? key,
    required this.isLoading,
    required this.onAddArticle,
    required this.onRefresh,
    required this.onManageUsers, // ✅ แก้ไข parameter
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        // ✅ เปลี่ยนจาก Row เป็น Column
        children: [
          // แถวแรก - ปุ่มเพิ่มบทความและ Refresh
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : onAddArticle,
                  icon: const Icon(Icons.add),
                  label: const Text('ເພີ່ມບົດຄວາມໃຫມ່'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: isLoading ? null : onRefresh,
                icon: isLoading
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor:
                              AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Icon(Icons.refresh),
                label: Text(isLoading ? 'ກຳລັງໂຫລດ...' : 'Refresh'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  padding:
                      const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // ✅ เพิ่มระยะห่าง
          // แถวที่สอง - ปุ่มจัดการผู้ใช้
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed:
                  isLoading ? null : onManageUsers, // ✅ เรียกใช้ onManageUsers
              icon: const Icon(Icons.people),
              label: const Text('ສະແດງຂໍ້ມູນຜູ້ໃຊ້'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.orange,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
