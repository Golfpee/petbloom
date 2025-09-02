import 'package:flutter/material.dart';
import 'dart:io';
import 'package:petbloom_app/services/image_service.dart'; // เพิ่ม import

class ArticleForm extends StatefulWidget {
  final String? initialTitle;
  final String? initialContent;
  final String? initialCategory;
  final List<String>? initialTags;
  final String? initialImageUrl;
  final Function(String title, String content, String category,
      List<String> tags, File? imageFile) onSubmit;
  final bool isLoading;

  const ArticleForm({
    Key? key,
    this.initialTitle,
    this.initialContent,
    this.initialCategory,
    this.initialTags,
    this.initialImageUrl,
    required this.onSubmit,
    this.isLoading = false,
  }) : super(key: key);

  @override
  State<ArticleForm> createState() => _ArticleFormState();
}

class _ArticleFormState extends State<ArticleForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _tagsController = TextEditingController();

  String _selectedCategory = '';
  File? _selectedImage;
  String? _imageUrl;
  bool _isImageLoading = false; // เพิ่มตัวแปรนี้

  // รายการหมวดหมู่
  final List<String> _categories = [
    'ສຸຂະພາບ',
    'ອາຫານ',
    'ການຝຶກ',
    'ພຶດຕິກຳ',
    'ອື່ນໆ',
  ];

  @override
  void initState() {
    super.initState();
    _initializeForm();
  }

  void _initializeForm() {
    _titleController.text = widget.initialTitle ?? '';
    _contentController.text = widget.initialContent ?? '';

    if (widget.initialCategory != null &&
        widget.initialCategory!.isNotEmpty &&
        _categories.contains(widget.initialCategory)) {
      _selectedCategory = widget.initialCategory!;
    } else if (_categories.isNotEmpty) {
      _selectedCategory = _categories.first;
    }

    _imageUrl = widget.initialImageUrl;

    if (widget.initialTags != null && widget.initialTags!.isNotEmpty) {
      _tagsController.text = widget.initialTags!.join(', ');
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

  // ✅ แก้ไขฟังก์ชัน _selectImage ให้ทำงานจริง
  void _selectImage() async {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('ເລືອກຈາກແກລເລີ'),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickImageFromGallery();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('ຖ່າຍຮູບ'),
                onTap: () async {
                  Navigator.pop(context);
                  await _pickImageFromCamera();
                },
              ),
              if (_selectedImage != null ||
                  (_imageUrl != null && _imageUrl!.isNotEmpty))
                ListTile(
                  leading: const Icon(Icons.delete, color: Colors.red),
                  title: const Text('ລຶບຮູບພາບ',
                      style: TextStyle(color: Colors.red)),
                  onTap: () {
                    Navigator.pop(context);
                    _removeImage();
                  },
                ),
            ],
          ),
        );
      },
    );
  }

  // ✅ เพิ่มฟังก์ชันเลือกรูปจากแกลลอรี่
  Future<void> _pickImageFromGallery() async {
    setState(() {
      _isImageLoading = true;
    });

    try {
      final File? imageFile = await ImageService.pickImageFromGallery();

      if (imageFile != null) {
        // ตรวจสอบขนาดไฟล์
        bool isValidSize = await ImageService.isFileSizeValid(imageFile);

        if (!isValidSize) {
          _showErrorSnackBar('ຂະໜາດໄຟລ໌ໃຫຍ່ເກີນໄປ (ສູງສຸດ 10MB)');
          return;
        }

        setState(() {
          _selectedImage = imageFile;
          _imageUrl = null; // ล้างรูปเก่า
        });

        _showSuccessSnackBar('ເລືອກຮູບພາບສຳເລັດ');
      }
    } catch (e) {
      _showErrorSnackBar('ເກີດຂໍ້ຜິດພາດໃນການເລືອກຮູບພາບ: $e');
    } finally {
      setState(() {
        _isImageLoading = false;
      });
    }
  }

  // ✅ เพิ่มฟังก์ชันถ่ายรูปจากกล้อง
  Future<void> _pickImageFromCamera() async {
    setState(() {
      _isImageLoading = true;
    });

    try {
      final File? imageFile = await ImageService.pickImageFromCamera();

      if (imageFile != null) {
        // ตรวจสอบขนาดไฟล์
        bool isValidSize = await ImageService.isFileSizeValid(imageFile);

        if (!isValidSize) {
          _showErrorSnackBar('ຂະໜາດໄຟລ໌ໃຫຍ່ເກີນໄປ (ສູງສຸດ 10MB)');
          return;
        }

        setState(() {
          _selectedImage = imageFile;
          _imageUrl = null; // ล้างรูปเก่า
        });

        _showSuccessSnackBar('ຖ່າຍຮູບສຳເລັດ');
      }
    } catch (e) {
      _showErrorSnackBar('ເກີດຂໍ້ຜິດພາດໃນການຖ່າຍຮູບ: $e');
    } finally {
      setState(() {
        _isImageLoading = false;
      });
    }
  }

  // ✅ เพิ่มฟังก์ชันลบรูปภาพ
  void _removeImage() {
    setState(() {
      _selectedImage = null;
      _imageUrl = null;
    });
    _showSuccessSnackBar('ລຶບຮູບພາບສຳເລັດ');
  }

  // ✅ เพิ่มฟังก์ชันแสดง SnackBar
  void _showSuccessSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final tags = _parseTagsFromString(_tagsController.text);

      widget.onSubmit(
        _titleController.text.trim(),
        _contentController.text.trim(),
        _selectedCategory,
        tags,
        _selectedImage,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Form(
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

          // ✅ ส่วนรูปภาพ - แก้ไขให้ดูดีขึ้น
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('ຮູບພາບ', style: TextStyle(fontSize: 16)),
                      ElevatedButton.icon(
                        onPressed: _isImageLoading ? null : _selectImage,
                        icon: _isImageLoading
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Icon(Icons.add_photo_alternate),
                        label: Text(
                            _isImageLoading ? 'ກຳລັງໂຫລດ...' : 'ເລືອກຮູບພາພ'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // แสดงรูปภาพที่เลือก
                  if (_selectedImage != null) ...[
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _selectedImage!,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'ຂະໜາດໄຟລ໌: ${ImageService.getFileSizeString(_selectedImage!)}',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                  ] else if (_imageUrl != null && _imageUrl!.isNotEmpty) ...[
                    Container(
                      height: 200,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _imageUrl!,
                          fit: BoxFit.cover,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return const Center(
                              child: CircularProgressIndicator(),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(
                              child: Icon(Icons.error, size: 50),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'ຮູບພາບປັດຈຸບັນ',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                  ] else ...[
                    Container(
                      height: 120,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate,
                              size: 48, color: Colors.grey[400]),
                          const SizedBox(height: 8),
                          Text(
                            'ຍັງບໍ່ໄດ້ເລືອກຮູບພາບ',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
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
              onPressed: widget.isLoading ? null : _submitForm,
              child: widget.isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('ບັນທຶກ', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
