import 'dart:convert';
import 'package:flutter/services.dart';

import '../models/program.dart';
import 'program_repository.dart';

class AssetProgramRepository implements ProgramRepository {
  AssetProgramRepository._();
  static final AssetProgramRepository instance = AssetProgramRepository._();

  List<Program>? _cache;

  Future<List<Program>> _load() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString("assets/data/programs.json");
    final data = jsonDecode(raw) as List<dynamic>;
    _cache = data.map((e) => Program.fromJson(e as Map<String, dynamic>)).toList();
    return _cache!;
  }

  @override
  Future<List<Program>> getAllPrograms() => _load();

  @override
  Future<List<String>> getUniversities() async {
    final list = await _load();
    final set = list.map((p) => p.university).toSet().toList()..sort();
    return set;
  }

  @override
  Future<List<String>> getDepartments() async {
    final list = await _load();
    final set = list.map((p) => p.department).toSet().toList()..sort();
    return set;
  }

  @override
  Future<List<Program>> getProgramsByUniversity(String university) async {
    final list = await _load();
    return list.where((p) => p.university == university).toList();
  }

  @override
  Future<List<Program>> getProgramsByDepartment(String department) async {
    final list = await _load();
    return list.where((p) => p.department == department).toList();
  }

  @override
  Future<List<Program>> searchPrograms(String query) async {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return [];
    final list = await _load();
    return list.where((p) {
      return p.university.toLowerCase().contains(q) ||
          p.department.toLowerCase().contains(q) ||
          p.city.toLowerCase().contains(q);
    }).toList();
  }

  @override
  Future<Program?> getProgramById(String id) async {
    final list = await _load();
    try {
      return list.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
