import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/http_error_message.dart';
import '../../../../../core/utils/async_state.dart';
import '../../../../../core/utils/logger.dart';
import '../../../data/repositories/shared_account_repository.dart';
import '../../../domain/shared_account.dart';

part 'shared_account_detail_event.dart';
part 'shared_account_detail_state.dart';

/// 글자를 클립보드에 넣는 방법. 테스트에서 기기 클립보드 대신 쓴다.
typedef TextCopier = Future<void> Function(String text);

Future<void> copyToClipboard(String text) =>
    Clipboard.setData(ClipboardData(text: text));

/// 공유 계정 상세 시트의 상태를 관리하는 Bloc.
///
/// 목록에서 고른 계정을 바로 보여 주고, 상세를 다시 읽어 가린 비밀번호의 끝자리를
/// 채운다. 비밀번호 원문은 복사하거나 보기를 누를 때만 서버에서 받는다. 받은 원문은
/// 보기를 끄거나 시트를 닫으면 버린다.
class SharedAccountDetailBloc
    extends Bloc<SharedAccountDetailEvent, SharedAccountDetailState> {
  SharedAccountDetailBloc({
    required this.channelId,
    required SharedAccount account,
    required SharedAccountRepository repository,
    TextCopier copyText = copyToClipboard,
  }) : _repository = repository,
       _copyText = copyText,
       super(SharedAccountDetailState.success(SharedAccountDetail(account))) {
    on<SharedAccountDetailRequested>(_onLoad);
    on<SharedAccountIdentifierCopied>(_onIdentifierCopied);
    on<SharedAccountCredentialCopied>(_onCredentialCopied);
    on<SharedAccountCredentialRevealed>(_onCredentialRevealed);
    on<SharedAccountCredentialHidden>(_onCredentialHidden);
    on<SharedAccountEdited>(_onEdited);
    on<SharedAccountDeleteRequested>(_onDelete);
  }

  final int channelId;
  final SharedAccountRepository _repository;
  final TextCopier _copyText;

  /// 상태는 늘 성공이다. 실패는 [SharedAccountDetail.errorMessage] 로 알린다.
  SharedAccountDetail get _data =>
      (state as AsyncSuccess<SharedAccountDetail>).data;

  int get _accountId => _data.account.id;

  /// 계정을 고친 횟수. 고치기 전에 보낸 조회의 응답을 가려낸다.
  int _edits = 0;

  Future<void> _onLoad(
    SharedAccountDetailRequested event,
    Emitter<SharedAccountDetailState> emit,
  ) async {
    final edits = _edits;
    try {
      final account = await _repository.fetchAccount(channelId, _accountId);
      // 기다리는 사이 고쳤으면 이 응답은 고치기 전 값일 수 있다.
      if (edits != _edits) return;
      emit(SharedAccountDetailState.success(_data.copyWith(account: account)));
    } catch (e, s) {
      Logger.e('공유 계정 상세 조회 실패', tag: 'SharedAccount', error: e, stackTrace: s);
      _fail(emit, e, '계정 정보를 새로 읽지 못했어요.');
    }
  }

  Future<void> _onIdentifierCopied(
    SharedAccountIdentifierCopied event,
    Emitter<SharedAccountDetailState> emit,
  ) async {
    final identifier = _data.account.identifier;
    if (identifier == null || identifier.isEmpty) return;
    await _copyText(identifier);
    emit(
      SharedAccountDetailState.success(_data.copyWith(notice: '아이디를 복사했어요.')),
    );
  }

  /// 원문이 보이는 중이어도 서버에서 다시 받는다. 서버가 복사할 때마다 누가 복사했는지
  /// 기록을 남기므로, 복사는 늘 서버를 거친다.
  Future<void> _onCredentialCopied(
    SharedAccountCredentialCopied event,
    Emitter<SharedAccountDetailState> emit,
  ) async {
    if (_data.busy) return;
    emit(SharedAccountDetailState.success(_data.copyWith(busy: true)));
    try {
      final credential = await _repository.fetchCredential(
        channelId,
        _accountId,
      );
      // 받는 사이 시트를 닫았으면 클립보드에 넣지 않는다.
      if (isClosed) return;
      await _copyText(credential);
      emit(
        SharedAccountDetailState.success(
          _data.copyWith(busy: false, notice: '비밀번호를 복사했어요.'),
        ),
      );
    } catch (e, s) {
      Logger.e(
        '공유 계정 비밀번호 복사 실패',
        tag: 'SharedAccount',
        error: e,
        stackTrace: s,
      );
      _fail(emit, e, '비밀번호를 복사하지 못했어요.');
    }
  }

  Future<void> _onCredentialRevealed(
    SharedAccountCredentialRevealed event,
    Emitter<SharedAccountDetailState> emit,
  ) async {
    if (_data.busy) return;
    emit(SharedAccountDetailState.success(_data.copyWith(busy: true)));
    try {
      final credential = await _repository.fetchCredential(
        channelId,
        _accountId,
      );
      emit(
        SharedAccountDetailState.success(
          _data.copyWith(busy: false, revealedCredential: credential),
        ),
      );
    } catch (e, s) {
      Logger.e(
        '공유 계정 비밀번호 보기 실패',
        tag: 'SharedAccount',
        error: e,
        stackTrace: s,
      );
      _fail(emit, e, '비밀번호를 불러오지 못했어요.');
    }
  }

  void _onCredentialHidden(
    SharedAccountCredentialHidden event,
    Emitter<SharedAccountDetailState> emit,
  ) => emit(SharedAccountDetailState.success(_data.copyWith(hide: true)));

  /// 고친 계정으로 바꾼다. 비밀번호가 바뀌었을 수 있어 보던 원문은 버린다.
  void _onEdited(
    SharedAccountEdited event,
    Emitter<SharedAccountDetailState> emit,
  ) {
    _edits++;
    emit(
      SharedAccountDetailState.success(
        _data.copyWith(account: event.account, hide: true, notice: '계정을 고쳤어요.'),
      ),
    );
  }

  Future<void> _onDelete(
    SharedAccountDeleteRequested event,
    Emitter<SharedAccountDetailState> emit,
  ) async {
    if (_data.busy) return;
    emit(
      SharedAccountDetailState.success(
        _data.copyWith(busy: true, deleting: true),
      ),
    );
    try {
      await _repository.deleteAccount(channelId, _accountId);
      emit(
        SharedAccountDetailState.success(
          _data.copyWith(busy: false, deleting: false, deleted: true),
        ),
      );
    } catch (e, s) {
      Logger.e('공유 계정 삭제 실패', tag: 'SharedAccount', error: e, stackTrace: s);
      _fail(emit, e, '계정을 삭제하지 못했어요.');
    }
  }

  /// 실패를 알린다. 권한이 없어졌거나(403) 계정이 지워졌으면(404) 보이던 비밀번호도
  /// 버린다. 다시 보려면 서버가 권한을 확인한다.
  void _fail(
    Emitter<SharedAccountDetailState> emit,
    Object error,
    String fallback,
  ) => emit(
    SharedAccountDetailState.success(
      _data.copyWith(
        busy: false,
        deleting: false,
        hide:
            error is DioException &&
            const {403, 404}.contains(error.response?.statusCode),
        errorMessage: failureMessageOf(error, fallback),
      ),
    ),
  );
}
