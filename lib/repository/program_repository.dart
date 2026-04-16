import '../models/program.dart';

abstract class ProgramRepository {
  Future<List<Program>> getAllPrograms();

  Future<List<String>> getUniversities();
  Future<List<String>> getDepartments();

  Future<List<Program>> getProgramsByUniversity(String university);
  Future<List<Program>> getProgramsByDepartment(String department);

  Future<List<Program>> searchPrograms(String query);
  Future<Program?> getProgramById(String id);
}
