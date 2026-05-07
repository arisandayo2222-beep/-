import 'package:flutter/material.dart';

class DefaultCategory {
  final String id;
  final String name;
  final int colorValue;
  final IconData icon;

  const DefaultCategory({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.icon,
  });
}

const List<DefaultCategory> defaultCategories = [
  DefaultCategory(id: 'cat_food',      name: '食費',   colorValue: 0xFFEF5350, icon: Icons.restaurant),
  DefaultCategory(id: 'cat_transport', name: '交通費', colorValue: 0xFF42A5F5, icon: Icons.train),
  DefaultCategory(id: 'cat_housing',   name: '住居費', colorValue: 0xFF66BB6A, icon: Icons.home),
  DefaultCategory(id: 'cat_medical',   name: '医療費', colorValue: 0xFFEC407A, icon: Icons.local_hospital),
  DefaultCategory(id: 'cat_education', name: '教育費', colorValue: 0xFF7E57C2, icon: Icons.school),
  DefaultCategory(id: 'cat_leisure',   name: '娯楽費', colorValue: 0xFFFF7043, icon: Icons.sports_esports),
  DefaultCategory(id: 'cat_clothing',  name: '衣服費', colorValue: 0xFF26C6DA, icon: Icons.checkroom),
  DefaultCategory(id: 'cat_utility',   name: '光熱費', colorValue: 0xFFFFCA28, icon: Icons.bolt),
  DefaultCategory(id: 'cat_comm',      name: '通信費', colorValue: 0xFF8D6E63, icon: Icons.smartphone),
  DefaultCategory(id: 'cat_other',     name: 'その他', colorValue: 0xFF78909C, icon: Icons.more_horiz),
];
