import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:logger/logger.dart';
import 'package:mobile/configs/errors/errors.dart';
import 'package:mobile/core/constants/dio_cache_options.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/memberships/data/models/pmpro_membership_response_model.dart';
import 'package:mobile/features/memberships/data/sources/remote/pmpro_membership_api_service.dart';
import 'package:mobile/features/memberships/domain/repositories/pmpro_membership_repository.dart';
import 'package:mobile/injected_container.dart';

class PmproMembershipRepositoryImpl implements PmproMembershipRepository {
  final PmproMembershipApiService pmproMembershipApiService;
  final Logger logger = injector<Logger>();

  PmproMembershipRepositoryImpl({required this.pmproMembershipApiService});

  @override
  Future<DataState<PmproMembershipResponseModel>> getCurrentUserMembership(
    String token,
    int userId,
  ) async {
    try {
      final response =
          await pmproMembershipApiService.getMembershipLevelForUser(
              options: stateCacheOptions.toOptions());
      if (response.response.statusCode != 200) {
        return DataFailed(
          JetLagException('Failed to fetch membership level'),
        );
      }

      if (response.data == null) {
        return DataFailed(
          JetLagException('No membership level data found'),
        );
      }

      if (response.data is Map<String, dynamic>) {
        final membershipData = PmproMembershipResponseModel.fromJson(
          response.data as Map<String, dynamic>,
        );
        return DataSuccess(membershipData);
      } else if (response.data is bool && response.data == false) {
        return DataFailed(
          JetLagException('No membership level data found'),
        );
      } else {
        return DataFailed(
          JetLagException('Unexpected data type: ${response.data.runtimeType}'),
        );
      }
    } catch (e) {
      logger.e('Error fetching membership level: $e');
      return DataFailed(JetLagException('Error fetching membership level: $e'));
    }
  }
}
