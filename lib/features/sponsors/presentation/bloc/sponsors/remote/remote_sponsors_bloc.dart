import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:logger/logger.dart';
import 'package:mobile/core/resources/data_state.dart';
import 'package:mobile/features/sponsors/domain/entities/sponsor_with_featured_entity.dart';
import 'package:mobile/features/sponsors/domain/usecases/get_sponsors_use_cases.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_event.dart';
import 'package:mobile/features/sponsors/presentation/bloc/sponsors/remote/remote_sponsors_state.dart';
import 'package:mobile/injected_container.dart';

class RemoteSponsorsBloc
    extends Bloc<RemoteSponsorsEvent, RemoteSponsorsState> {
  final GetSponsorsUseCases _getSponsorsUseCases;

  RemoteSponsorsBloc(this._getSponsorsUseCases)
      : super(const RemoteSponsorsUnFetched()) {
    on<FetchRemoteSponsors>(_onFetchRemoteSponsors);
    on<RefreshRemoteSponsors>(_onRefreshRemoteSponsors);
  }

  Future<void> _onFetchRemoteSponsors(
      FetchRemoteSponsors event, Emitter<RemoteSponsorsState> emit) async {
    emit(const RemoteSponsorsLoading());
    final result = await _getSponsorsUseCases(null);
    injector<Logger>().i('RemoteSponsorsBloc: Fetching\nResult: $result');

    if (result is DataSuccess) {
      emit(RemoteSponsorsFetched(
          result.data as List<SponsorWithFeaturedEntity>));
    } else if (result is DataFailed) {
      emit(RemoteSponsorsError(
          result.exception?.message ?? 'An error occurred'));
    } else {
      emit(const RemoteSponsorsError('Unknown error occurred'));
    }
  }

  Future<void> _onRefreshRemoteSponsors(
      RefreshRemoteSponsors event, Emitter<RemoteSponsorsState> emit) async {
    emit(const RemoteSponsorsLoading());
    final result = await _getSponsorsUseCases(null);
    injector<Logger>().i('RemoteSponsorsBloc: Refreshing\nResult: $result');
    if (result is DataSuccess) {
      emit(RemoteSponsorsFetched(
          result.data as List<SponsorWithFeaturedEntity>));
    } else if (result is DataFailed) {
      emit(RemoteSponsorsError(
          result.exception?.message ?? 'An error occurred'));
    } else {
      emit(const RemoteSponsorsError('Unknown error occurred'));
    }
  }
}
