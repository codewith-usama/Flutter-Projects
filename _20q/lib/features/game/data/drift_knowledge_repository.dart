import '../../../core/database/app_database.dart';
import '../../../engine/models.dart';
import '../domain/knowledge_repository.dart';

class DriftKnowledgeRepository implements KnowledgeRepository {
  DriftKnowledgeRepository(this.database);
  final AppDatabase database;

  ({List<KnowledgeEntity> entities, List<KnowledgeProperty> properties})?
  _cache;

  Future<({List<KnowledgeEntity> entities, List<KnowledgeProperty> properties})>
  _knowledge() async => _cache ??= await database.loadKnowledge();

  @override
  Future<List<KnowledgeEntity>> getInitialCandidates() async =>
      (await _knowledge()).entities;

  @override
  Future<List<KnowledgeProperty>> getAvailableProperties() async =>
      (await _knowledge()).properties;

  @override
  Future<double?> getPropertyProbability(int entityId, int propertyId) async {
    final entities = (await _knowledge()).entities;
    for (final entity in entities) {
      if (entity.id == entityId) return entity.properties[propertyId];
    }
    return null;
  }
}
