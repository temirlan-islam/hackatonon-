import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import 'dart:convert';
import '../providers/user_profile_provider.dart';

class SettingsScreen extends StatelessWidget {
  final String language;
  final Function(String) onLanguageChanged;
  
  const SettingsScreen({
    super.key,
    required this.language,
    required this.onLanguageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isRu = language == 'ru';
    
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              const Color(0xFF636E72),
              const Color(0xFF2D3436),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  children: [
                    Text(
                      isRu ? 'Настройки' : 'Settings',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF8F9FA),
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(30),
                      topRight: Radius.circular(30),
                    ),
                  ),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        // Профиль пользователя
                        Consumer<UserProfileProvider>(
                          builder: (context, profileProvider, child) {
                            return Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  GestureDetector(
                                    onTap: () async {
                                      final result = await FilePicker.platform.pickFiles(
                                        type: FileType.image,
                                        withData: true,
                                      );
                                      
                                      if (result != null && result.files.single.bytes != null) {
                                        final bytes = result.files.single.bytes!;
                                        final base64Image = base64Encode(bytes);
                                        profileProvider.updateProfile(profileImageBase64: base64Image);
                                      }
                                    },
                                    child: Container(
                                      width: 80,
                                      height: 80,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: const Color(0xFF6C5CE7),
                                          width: 3,
                                        ),
                                        image: profileProvider.profileImageBase64 != null
                                            ? DecorationImage(
                                                image: MemoryImage(
                                                  base64Decode(profileProvider.profileImageBase64!),
                                                ),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                        color: profileProvider.profileImageBase64 == null
                                            ? Colors.grey[200]
                                            : null,
                                      ),
                                      child: profileProvider.profileImageBase64 == null
                                          ? const Icon(
                                              Icons.person_rounded,
                                              size: 40,
                                              color: Colors.grey,
                                            )
                                          : null,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  Text(
                                    profileProvider.hasProfile
                                        ? profileProvider.fullName
                                        : (isRu ? 'Добавить профиль' : 'Add Profile'),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D3436),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  ElevatedButton.icon(
                                    onPressed: () => _showEditProfileDialog(context, profileProvider, isRu),
                                    icon: const Icon(Icons.edit_rounded, size: 18),
                                    label: Text(isRu ? 'Редактировать' : 'Edit'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF6C5CE7),
                                      foregroundColor: Colors.white,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 10,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF6C5CE7).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: const Icon(
                                      Icons.language_rounded,
                                      color: Color(0xFF6C5CE7),
                                      size: 24,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Text(
                                    isRu ? 'Язык / Language' : 'Language / Язык',
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF2D3436),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: language == 'ru'
                                            ? const LinearGradient(
                                                colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
                                              )
                                            : null,
                                        color: language == 'ru' ? null : Colors.grey[200],
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: language == 'ru'
                                            ? [
                                                BoxShadow(
                                                  color: const Color(0xFF6C5CE7).withOpacity(0.3),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () => onLanguageChanged('ru'),
                                          borderRadius: BorderRadius.circular(16),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 16),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                const Text('🇷🇺', style: TextStyle(fontSize: 24)),
                                                const SizedBox(width: 8),
                                                Text(
                                                  'Русский',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: language == 'ru'
                                                        ? Colors.white
                                                        : const Color(0xFF2D3436),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Container(
                                      decoration: BoxDecoration(
                                        gradient: language == 'en'
                                            ? const LinearGradient(
                                                colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
                                              )
                                            : null,
                                        color: language == 'en' ? null : Colors.grey[200],
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: language == 'en'
                                            ? [
                                                BoxShadow(
                                                  color: const Color(0xFF6C5CE7).withOpacity(0.3),
                                                  blurRadius: 10,
                                                  offset: const Offset(0, 4),
                                                ),
                                              ]
                                            : null,
                                      ),
                                      child: Material(
                                        color: Colors.transparent,
                                        child: InkWell(
                                          onTap: () => onLanguageChanged('en'),
                                          borderRadius: BorderRadius.circular(16),
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 16),
                                            child: Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                const Text('🇬🇧', style: TextStyle(fontSize: 24)),
                                                const SizedBox(width: 8),
                                                Text(
                                                  'English',
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    color: language == 'en'
                                                        ? Colors.white
                                                        : const Color(0xFF2D3436),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [Color(0xFF6C5CE7), Color(0xFFA29BFE)],
                            ),
                            borderRadius: BorderRadius.circular(24),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF6C5CE7).withOpacity(0.3),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              ),
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isRu ? 'Финансовый ассистент v1.0' : 'Finance Assistant v1.0',
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                isRu 
                                    ? 'Управление финансами с AI-аналитикой'
                                    : 'Financial management with AI analytics',
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _FeatureItem(
                                isRu ? '📊 Импорт банковских выписок CSV' : '📊 Import CSV bank statements',
                                isRu,
                              ),
                              const SizedBox(height: 12),
                              _FeatureItem(
                                isRu ? '🏷️ Автоматическая классификация трат' : '🏷️ Automatic expense categorization',
                                isRu,
                              ),
                              const SizedBox(height: 12),
                              _FeatureItem(
                                isRu ? '📱 Управление подписками' : '📱 Subscription management',
                                isRu,
                              ),
                              const SizedBox(height: 12),
                              _FeatureItem(
                                isRu ? '🤖 AI финансовые рекомендации' : '🤖 AI financial recommendations',
                                isRu,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, UserProfileProvider profileProvider, bool isRu) {
    final firstNameController = TextEditingController(text: profileProvider.firstName);
    final lastNameController = TextEditingController(text: profileProvider.lastName);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isRu ? 'Редактировать профиль' : 'Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: firstNameController,
                decoration: InputDecoration(
                  labelText: isRu ? 'Имя' : 'First Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: lastNameController,
                decoration: InputDecoration(
                  labelText: isRu ? 'Фамилия' : 'Last Name',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(isRu ? 'Отмена' : 'Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              profileProvider.updateProfile(
                firstName: firstNameController.text.trim(),
                lastName: lastNameController.text.trim(),
              );
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF6C5CE7),
              foregroundColor: Colors.white,
            ),
            child: Text(isRu ? 'Сохранить' : 'Save'),
          ),
        ],
      ),
    );
  }
}

class _FeatureItem extends StatelessWidget {
  final String text;
  final bool isRu;

  const _FeatureItem(this.text, this.isRu);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.2),
            borderRadius: BorderRadius.circular(8),
          ),
          child: const Icon(
            Icons.check_circle_outline_rounded,
            color: Colors.white,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              color: Colors.white,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

