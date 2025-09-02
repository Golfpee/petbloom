import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:petbloom_app/models/article_model.dart';
import 'package:petbloom_app/services/article_service.dart';
import 'package:petbloom_app/services/image_service.dart';
import 'package:petbloom_app/widgets/custom_widgets.dart';
import 'dart:io';

class AddArticleScreen extends StatefulWidget {
  const AddArticleScreen({Key? key}) : super(key: key);

  @override
  State<AddArticleScreen> createState() => _AddArticleScreenState();
}

class _AddArticleScreenState extends State<AddArticleScreen> {
  // Form controllers และตัวแปรต่างๆ
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagsController = TextEditingController();

  bool _isLoading = false;
  bool _isPublished = false;
  String _selectedCategory = '';
  String _selectedAnimal = '';
  File? _selectedImage;
  bool _isUploadingImage = false;

  // รายการหมวดหมู่
  final List<String> _categories = [
    'ສຸຂະພາບ',
    'ອາຫານ',
    'ການຝຶກ',
    'ພຶດຕິກຳ',
    'ອື່ນໆ',
  ];

  // รายการสัตว์
  final List<String> _animals = [
    'ໝາ',
    'ແມວ',
    'ນົກ',
    'ປາ',
    'ກະຕ່າຍ',
    'ໜູແຮມເຕີ້',
    'ງູ',
    'ມ້າ',
  ];

  @override
  void initState() {
    super.initState();
    // ตั้งค่าหมวดหมู่เริ่มต้น
    if (_categories.isNotEmpty) {
      _selectedCategory = _categories.first;
    }
    // ตั้งค่าสัตว์เริ่มต้น
    if (_animals.isNotEmpty) {
      _selectedAnimal = _animals.first;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  List<String> _parseTagsFromString(String tagsString) {
    return tagsString
        .split(',')
        .map((tag) => tag.trim())
        .where((tag) => tag.isNotEmpty)
        .toList();
  }

  void _showImagePicker() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(20),
              topRight: Radius.circular(20),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 40,
                  height: 4,
                  margin: const EdgeInsets.only(top: 8),
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        'ເລືອກຮູບພາບ',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: _buildImagePickerOption(
                              icon: Icons.camera_alt,
                              label: 'ຖ່າຍຮູບ',
                              color: Colors.blue,
                              onTap: () async {
                                Navigator.pop(context);
                                await _pickImageFromCamera();
                              },
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: _buildImagePickerOption(
                              icon: Icons.photo_library,
                              label: 'ເລືອກຈາກແກລເລີ',
                              color: Colors.green,
                              onTap: () async {
                                Navigator.pop(context);
                                await _pickImageFromGallery();
                              },
                            ),
                          ),
                        ],
                      ),
                      if (_selectedImage != null) ...[
                        const SizedBox(height: 16),
                        _buildImagePickerOption(
                          icon: Icons.delete,
                          label: 'ລົບຮູບພາບ',
                          color: Colors.red,
                          onTap: () {
                            Navigator.pop(context);
                            setState(() => _selectedImage = null);
                          },
                        ),
                      ],
                      const SizedBox(height: 10),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildImagePickerOption({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.3)),
          borderRadius: BorderRadius.circular(12),
          color: color.withOpacity(0.1),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImageFromCamera() async {
    setState(() => _isUploadingImage = true);

    try {
      final image = await ImageService.pickImageFromCamera();
      if (image != null) {
        setState(() => _selectedImage = image);
        _showSnackBar('ຖ່າຍຮູບສຳເລັດ', Colors.green);
      }
    } catch (e) {
      _showSnackBar('ເກີດຂໍ້ຜິດພາດໃນການຖ່າຍຮູບ: ${e.toString()}', Colors.red);
    } finally {
      setState(() => _isUploadingImage = false);
    }
  }

  Future<void> _pickImageFromGallery() async {
    setState(() => _isUploadingImage = true);

    try {
      final image = await ImageService.pickImageFromGallery();
      if (image != null) {
        setState(() => _selectedImage = image);
        _showSnackBar('ເລືອກຮູບພາບສຳເລັດ', Colors.green);
      }
    } catch (e) {
      _showSnackBar(
          'ເກີດຂໍ້ຜິດພາດໃນການເລືອກຮູບພາບ: ${e.toString()}', Colors.red);
    } finally {
      setState(() => _isUploadingImage = false);
    }
  }

  void _showSnackBar(String message, Color color) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: color,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception('ບໍ່ພົບຜູ້ໃຊ້');
      }

      if (_selectedCategory.isEmpty) {
        throw Exception('ກະລຸນາເລືອກໝວດໝູ່');
      }

      if (_selectedAnimal.isEmpty) {
        throw Exception('ກະລຸນາເລືອກສັດ');
      }

      // แปลง tags และเพิ่มสัตว์เป็น tag ด้วย
      final tags = _parseTagsFromString(_tagsController.text);
      if (!tags.contains(_selectedAnimal)) {
        tags.add(_selectedAnimal);
      }

      // เรียกใช้ ArticleService พร้อมส่ง imageFile
      await ArticleService.createArticle(
        Article(
          id: '',
          title: _titleController.text.trim(),
          content: _contentController.text.trim(),
          category: _selectedCategory,
          imageUrl: '', // จะถูกสร้างใน createArticle
          authorId: user.uid,
          authorName: user.displayName ?? 'Admin',
          isPublished: _isPublished,
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
          adminId: user.uid,
          adminName: user.displayName ?? 'Admin',
          adminEmail: user.email ?? '',
          animalType: _selectedAnimal,
        ),
        title: _titleController.text.trim(),
        content: _contentController.text.trim(),
        category: _selectedCategory,
        animalType: _selectedAnimal,
        tags: tags,
        imageFile: _selectedImage, // ส่งไฟล์รูปภาพ
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isPublished
                ? 'ບົດຄວາມຖືກສ້າງແລະເຜີຍແຜ່ສຳເລັດ'
                : 'ບົດຄວາມຖືກບັນທຶກເປັນຮ່າງສຳເລັດ'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context, true);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('ເກີດຂໍ້ຜິດພາດ: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const CustomAppBar(
        title: 'ເພີ່ມບົດຄວາມໃຫມ່',
        showBackButton: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ช่องหัวข้อ
              TextFormField(
                controller: _titleController,
                decoration: const InputDecoration(
                  labelText: 'ຫົວຂໍ້ບົດຄວາມ',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'ກະລຸນາໃສ່ຫົວຂໍ້ບົດຄວາມ';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // เลือกหมวดหมู่
              DropdownButtonFormField<String>(
                value: _selectedCategory.isNotEmpty &&
                        _categories.contains(_selectedCategory)
                    ? _selectedCategory
                    : null,
                decoration: const InputDecoration(
                  labelText: 'ໝວດໝູ່',
                  border: OutlineInputBorder(),
                ),
                items: _categories.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(category),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedCategory = value ?? '';
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'ກະລຸນາເລືອກໝວດໝູ່';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // เลือกสัตว์
              DropdownButtonFormField<String>(
                value: _selectedAnimal.isNotEmpty &&
                        _animals.contains(_selectedAnimal)
                    ? _selectedAnimal
                    : null,
                decoration: const InputDecoration(
                  labelText: 'ປະເພດສັດ',
                  border: OutlineInputBorder(),
                ),
                items: _animals.map((animal) {
                  return DropdownMenuItem(
                    value: animal,
                    child: Text(animal),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedAnimal = value ?? '';
                  });
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'ກະລຸນາເລືອກປະເພດສັດ';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // ช่องเนื้อหา
              TextFormField(
                controller: _contentController,
                decoration: const InputDecoration(
                  labelText: 'ເນື້ອຫາບົດຄວາມ',
                  border: OutlineInputBorder(),
                  alignLabelWithHint: true,
                ),
                maxLines: 8,
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'ກະລຸນາໃສ່ເນື້ອຫາບົດຄວາມ';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              // ช่องแท็ก
              TextFormField(
                controller: _tagsController,
                decoration: const InputDecoration(
                  labelText: '#ແທັກ',
                  border: OutlineInputBorder(),
                  hintText: 'ອາຫານ, ການຝຶກ, ສຸຂະພາບ',
                ),
              ),

              const SizedBox(height: 16),

              // ส่วนรูปภาพ - ปรับปรุงใหม่
              Card(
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
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.image,
                                color: Colors.blue[600],
                                size: 24,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'ຮູບພາບ',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                          if (_isUploadingImage)
                            const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          else
                            TextButton.icon(
                              onPressed: _showImagePicker,
                              icon: Icon(
                                _selectedImage != null
                                    ? Icons.edit
                                    : Icons.add_photo_alternate,
                                size: 20,
                              ),
                              label: Text(_selectedImage != null
                                  ? 'ປ່ຽນຮູບພາບ'
                                  : 'ເລືອກຮູບພາບ'),
                            ),
                        ],
                      ),
                      if (_selectedImage != null) ...[
                        const SizedBox(height: 16),
                        Stack(
                          children: [
                            Container(
                              height: 200,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(12),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.1),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: Image.file(
                                  _selectedImage!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            ),
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                decoration: BoxDecoration(
                                  color: Colors.black.withOpacity(0.5),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: IconButton(
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                  onPressed: () {
                                    setState(() => _selectedImage = null);
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        const SizedBox(height: 16),
                        Container(
                          height: 120,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            color: Colors.grey[100],
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.grey[300]!,
                              style: BorderStyle.solid,
                            ),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.image_outlined,
                                size: 48,
                                color: Colors.grey[400],
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'ຍັງບໍ່ໄດ້ເລືອກຮູບພາບ',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              // ส่วนเผยแพร่บทความ
              Card(
                elevation: 2,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                  side: BorderSide(
                    color: _isPublished ? Colors.green : Colors.orange,
                    width: 1,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Icon(
                            _isPublished
                                ? Icons.visibility
                                : Icons.visibility_off,
                            color: _isPublished ? Colors.green : Colors.orange,
                            size: 24,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _isPublished
                                      ? 'ເຜີຍແຜ່ບົດຄວາມ'
                                      : 'ບັນທຶກເປັນຮ່າງ',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: _isPublished
                                        ? Colors.green[700]
                                        : Colors.orange[700],
                                  ),
                                ),
                                Text(
                                  _isPublished
                                      ? 'ບົດຄວາມຈະສາມາດເຫັນໄດ້ຈາກຜູ້ໃຊ້ທົ່ວໄປ'
                                      : 'ບົດຄວາມຈະບໍ່ສາມາດເຫັນໄດ້ຈາກຜູ້ໃຊ້ທົ່ວໄປ',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _isPublished,
                            onChanged: (value) {
                              setState(() => _isPublished = value);
                            },
                            activeColor: Colors.green,
                            inactiveThumbColor: Colors.orange,
                            inactiveTrackColor: Colors.orange[200],
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _isPublished
                              ? Colors.green[50]
                              : Colors.orange[50],
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isPublished
                                  ? Icons.check_circle
                                  : Icons.schedule,
                              color:
                                  _isPublished ? Colors.green : Colors.orange,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isPublished
                                  ? 'ພ້ອມເຜີຍແຜ່ທັນທີຫຼັງບັນທຶກ'
                                  : 'ບັນທຶກເປັນຮ່າງ - ສາມາດເຜີຍແຜ່ໃນພາຍຫຼັງ',
                              style: TextStyle(
                                color: _isPublished
                                    ? Colors.green[700]
                                    : Colors.orange[700],
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ปุ่มบันทึก
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _handleSubmit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _isPublished ? Colors.green : Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(_isPublished ? Icons.publish : Icons.save),
                            const SizedBox(width: 8),
                            Text(
                              _isPublished ? 'ເຜີຍແຜ່ບົດຄວາມ' : 'ບັນທຶກຮ່າງ',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
