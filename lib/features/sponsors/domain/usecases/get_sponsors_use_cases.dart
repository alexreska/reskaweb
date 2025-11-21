import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/core/usecase/use_case.dart';
import 'package:mobile/features/sponsors/domain/entities/sponsor_with_featured_entity.dart';
import 'package:mobile/features/sponsors/domain/repositories/sponsors_repository.dart';

class GetSponsorsUseCases
    implements UseCase<DataState<List<SponsorWithFeaturedEntity>>, void> {
  final SponsorsRepository _sponsorsRepository;

  GetSponsorsUseCases(this._sponsorsRepository);

  @override
  Future<DataState<List<SponsorWithFeaturedEntity>>> call(void _) {
    return _sponsorsRepository.getSponsorsWithFeaturedImage();
  }
}
