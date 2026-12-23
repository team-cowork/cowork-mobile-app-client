import 'dart:async';

import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../data/repositories/shared_account_repository.dart';
import '../../../domain/shared_account.dart';

part 'shared_accounts_event.dart';
part 'shared_accounts_state.dart';

/// 계정 공유 채널의 계정 목록을 관리하는 Bloc.
///
/// 서버가 계정 변경을 실시간으로 알리지 않아, 등록·수정·삭제 뒤와 당겨서 새로고침할
/// 때 목록을 다시 읽는다.
class SharedAccountsBloc
    extends Bloc<SharedAccountsEvent, SharedAccountsState> {
  SharedAccountsBloc({
    required this.channelId,
    required SharedAccountRepository repository,
  }) : _repository = repository,
       super(const SharedAccountsState.initial()) {
    on<SharedAccountsRequested>(_onLoad);
    on<SharedAccountsRefreshed>(_onRefresh);
  }

  final int channelId;
  final SharedAccountRepository _repository;

  Future<void> _onLoad(
    SharedAccountsRequested event,
    Emitter<SharedAccountsState> emit,
  ) async {
    emit(const SharedAccountsState.loading());
    try {
      final accounts = await _repository.fetchAccounts(channelId);
      emit(SharedAccountsState.success(SharedAccountsData(accounts: accounts)));
    } catch (e, s) {
      Logger.e('공유 계정 조회 실패', tag: 'SharedAccounts', error: e, stackTrace: s);
      emit(SharedAccountsState.failure(failureMessageOf(e)));
    }
  }

  /// 목록만 다시 읽는다. 실패하면 보이던 목록을 두고 사유를 알린다.
  Future<void> _onRefresh(
    SharedAccountsRefreshed event,
    Emitter<SharedAccountsState> emit,
  ) async {
    final current = state;
    if (current is! AsyncSuccess<SharedAccountsData>) {
      event.done?.complete();
      return;
    }
    // 같은 사유로 또 실패해도 화면이 다시 알리도록, 직전 사유를 먼저 지운다.
    if (current.data.errorMessage != null) {
      emit(
        SharedAccountsState.success(
          SharedAccountsData(accounts: current.data.accounts),
        ),
      );
    }
    try {
      final accounts = await _repository.fetchAccounts(channelId);
      emit(SharedAccountsState.success(SharedAccountsData(accounts: accounts)));
    } catch (e, s) {
      Logger.e('공유 계정 새로고침 실패', tag: 'SharedAccounts', error: e, stackTrace: s);
      emit(
        SharedAccountsState.success(
          current.data.withError(failureMessageOf(e, '목록을 새로 읽지 못했어요.')!),
        ),
      );
    } finally {
      event.done?.complete();
    }
  }
}
