import '../../../engine/models.dart';

abstract interface class KnowledgeRepository {
  Future<List<KnowledgeEntity>> getInitialCandidates();
  Future<List<KnowledgeProperty>> getAvailableProperties();
  Future<double?> getPropertyProbability(int entityId, int propertyId);
}
