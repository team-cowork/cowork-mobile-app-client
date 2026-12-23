import 'dart:async';

import 'package:cowork_app/core/utils/async_state.dart';
import 'package:cowork_app/feature/notes/data/repositories/notes_repository.dart';
import 'package:cowork_app/feature/notes/domain/note.dart';
import 'package:cowork_app/feature/notes/presentation/blocs/notes/notes_bloc.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

/// 조회·삭제마다 completer 를 하나씩 내주고, 언제 어떤 결과로 끝낼지는 테스트가
/// 정한다.
class _HeldNotes extends Fake implements NotesRepository {
  final List<Completer<List<Note>>> calls = [];
  final List<Completer<void>> deletes = [];

  /// 조회마다 받은 채널 id. 회의록 탭에서 읽으면 null 이다.
  final List<int?> channelIds = [];

  @override
  Future<List<Note>> fetchNotes({int? channelId}) {
    final call = Completer<List<Note>>();
    calls.add(call);
    channelIds.add(channelId);
    return call.future;
  }

  @override
  Future<void> deleteNote(Note note) {
    final call = Completer<void>();
    deletes.add(call);
    return call.future;
  }
}

Note _note(String title) => Note(
  id: title.hashCode,
  channelId: 10,
  templateId: 1,
  title: title,
  tags: const [],
  author: const NoteAuthor(authorId: 1, name: '', initial: '', date: ''),
);

List<String> _titles(NotesState state) => switch (state) {
  AsyncSuccess(:final data) => [for (final note in data) note.title],
  _ => const [],
};

void main() {
  late _HeldNotes repository;
  late NotesBloc bloc;
  late List<NotesState> states;
  late List<String> failures;

  setUp(() {
    repository = _HeldNotes();
    bloc = NotesBloc(repository);
    states = [];
    bloc.stream.listen(states.add);
    failures = [];
    bloc.failures.listen(failures.add);
  });

  tearDown(() => bloc.close());

  /// 처음 읽어 목록을 띄워 둔다.
  Future<void> loaded(List<String> titles) async {
    bloc.add(const NotesRequested());
    await pumpEventQueue();
    repository.calls.last.complete([for (final t in titles) _note(t)]);
    await pumpEventQueue();
    states.clear();
  }

  test('회의록 탭은 채널을 정하지 않고 읽는다', () async {
    bloc.add(const NotesRequested());
    await pumpEventQueue();

    expect(repository.channelIds, [null]);
  });

  test('채널을 정해 만들면 그 채널의 회의록만 읽는다', () async {
    final channelBloc = NotesBloc(repository, channelId: 11);
    addTearDown(channelBloc.close);

    channelBloc.add(const NotesRequested());
    await pumpEventQueue();

    expect(repository.channelIds, [11]);
  });

  test('목록이 있으면 다시 읽는 동안 로딩으로 바꾸지 않는다', () async {
    await loaded(['처음']);

    bloc.add(const NotesRequested());
    await pumpEventQueue();
    expect(states, isEmpty);

    repository.calls.last.complete([_note('갱신')]);
    await pumpEventQueue();
    expect(states.map(_titles), [
      ['갱신'],
    ]);
  });

  test('늦게 온 이전 조회 응답은 새 목록을 덮지 않는다', () async {
    await loaded(['처음']);

    bloc
      ..add(const NotesRequested())
      ..add(const NotesRequested());
    await pumpEventQueue();
    final [older, newer] = repository.calls.sublist(1);

    newer.complete([_note('새 목록')]);
    await pumpEventQueue();
    older.complete([_note('옛 목록')]);
    await pumpEventQueue();

    expect(_titles(bloc.state), ['새 목록']);
  });

  test('다시 읽기에 실패하면 보던 목록은 두고 실패를 한 번 알린다', () async {
    await loaded(['처음']);

    bloc.add(const NotesRequested());
    await pumpEventQueue();
    repository.calls.last.completeError(Exception('네트워크'));
    await pumpEventQueue();

    expect(states, isEmpty);
    expect(_titles(bloc.state), ['처음']);
    expect(failures, ['회의록 목록을 새로 고치지 못했어요.']);
  });

  group('채널 하나의 회의록을 다시 읽다', () {
    DioException failureOf(int status) {
      final options = RequestOptions();
      return DioException(
        requestOptions: options,
        response: Response<String>(requestOptions: options, statusCode: status),
      );
    }

    Future<NotesState> refreshFailing(int status, {int? channelId}) async {
      final bloc = NotesBloc(repository, channelId: channelId);
      addTearDown(bloc.close);
      bloc.add(const NotesRequested());
      await pumpEventQueue();
      repository.calls.last.complete([_note('처음')]);
      await pumpEventQueue();
      bloc.add(const NotesRequested());
      await pumpEventQueue();
      repository.calls.last.completeError(failureOf(status));
      await pumpEventQueue();
      return bloc.state;
    }

    for (final status in [403, 404]) {
      test('$status 로 거절되면 보던 목록을 버린다', () async {
        expect(
          await refreshFailing(status, channelId: 11),
          isA<AsyncFailure<List<Note>>>(),
        );
      });
    }

    test('일시적으로 실패하면 보던 목록을 둔다', () async {
      expect(_titles(await refreshFailing(500, channelId: 11)), ['처음']);
    });

    test('여러 채널을 모으는 회의록 탭은 거절돼도 목록을 둔다', () async {
      expect(_titles(await refreshFailing(403)), ['처음']);
    });
  });

  test('겹친 다시 읽기가 모두 실패해도 마지막 조회만 알린다', () async {
    await loaded(['처음']);

    bloc
      ..add(const NotesRequested())
      ..add(const NotesRequested());
    await pumpEventQueue();
    final [older, newer] = repository.calls.sublist(1);

    older.completeError(Exception('네트워크'));
    await pumpEventQueue();
    expect(failures, isEmpty);

    newer.completeError(Exception('네트워크'));
    await pumpEventQueue();
    expect(failures, ['회의록 목록을 새로 고치지 못했어요.']);
  });

  test('다시 읽는 사이 화면이 닫힌 뒤 실패해도 예외 없이 끝낸다', () async {
    await loaded(['처음']);

    bloc.add(const NotesRequested());
    await pumpEventQueue();
    // 로그아웃·세션 만료로 셸이 내려가 Bloc 이 닫힌다.
    final closing = bloc.close();
    await pumpEventQueue();
    repository.calls.last.completeError(Exception('네트워크'));
    await closing;
    await pumpEventQueue();

    expect(failures, isEmpty);
  });

  group('당겨서 새로고침의 done', () {
    test('읽어 오면 완료한다', () async {
      await loaded(['처음']);
      final done = Completer<void>();

      bloc.add(NotesRequested(done: done));
      await pumpEventQueue();
      expect(done.isCompleted, isFalse);

      repository.calls.last.complete([_note('갱신')]);
      await pumpEventQueue();
      expect(done.isCompleted, isTrue);
    });

    test('실패해도 완료한다', () async {
      await loaded(['처음']);
      final done = Completer<void>();

      bloc.add(NotesRequested(done: done));
      await pumpEventQueue();
      repository.calls.last.completeError(Exception('네트워크'));
      await pumpEventQueue();

      expect(done.isCompleted, isTrue);
      expect(failures, ['회의록 목록을 새로 고치지 못했어요.']);
    });

    test('더 새 조회에 밀려 응답을 버려도 완료한다', () async {
      await loaded(['처음']);
      final older = Completer<void>();

      bloc
        ..add(NotesRequested(done: older))
        ..add(const NotesRequested());
      await pumpEventQueue();
      repository.calls[1].complete([_note('옛 목록')]);
      await pumpEventQueue();

      expect(older.isCompleted, isTrue);
      expect(_titles(bloc.state), ['처음']);
    });
  });

  test('목록이 없을 때 실패하면 알리지 않고 오류 화면으로 간다', () async {
    bloc.add(const NotesRequested());
    await pumpEventQueue();
    expect(bloc.state, isA<AsyncLoading<List<Note>>>());

    repository.calls.last.completeError(Exception('네트워크'));
    await pumpEventQueue();
    expect(bloc.state, isA<AsyncFailure<List<Note>>>());
    expect(failures, isEmpty);
  });

  group('삭제', () {
    test('서버 응답을 기다리지 않고 목록에서 먼저 뺀다', () async {
      await loaded(['하나', '둘', '셋']);

      bloc.add(NoteDeleteRequested(_note('둘')));
      await pumpEventQueue();
      expect(_titles(bloc.state), ['하나', '셋']);

      repository.deletes.last.complete();
      await pumpEventQueue();
      expect(_titles(bloc.state), ['하나', '셋']);
      expect(failures, isEmpty);
    });

    test('지우고 나면 로딩 없이 다시 읽어 서버 목록으로 맞춘다', () async {
      await loaded(['하나', '둘', '셋']);
      final readsBefore = repository.calls.length;

      bloc.add(NoteDeleteRequested(_note('둘')));
      await pumpEventQueue();
      repository.deletes.last.complete();
      await pumpEventQueue();
      expect(repository.calls.length, readsBefore + 1);

      // 그사이 다른 사람이 '넷'을 썼다.
      repository.calls.last.complete([_note('넷'), _note('하나'), _note('셋')]);
      await pumpEventQueue();

      expect(states.whereType<AsyncLoading<List<Note>>>(), isEmpty);
      expect(_titles(bloc.state), ['넷', '하나', '셋']);
    });

    test('지운 뒤 다시 읽기에 실패하면 지운 채로 두고 다시 읽기 실패만 알린다', () async {
      await loaded(['하나', '둘', '셋']);

      bloc.add(NoteDeleteRequested(_note('둘')));
      await pumpEventQueue();
      repository.deletes.last.complete();
      await pumpEventQueue();
      repository.calls.last.completeError(Exception('네트워크'));
      await pumpEventQueue();

      expect(_titles(bloc.state), ['하나', '셋']);
      expect(failures, ['회의록 목록을 새로 고치지 못했어요.']);
    });

    test('실패하면 원래 자리에 되돌리고 실패를 한 번 알린다', () async {
      await loaded(['하나', '둘', '셋']);

      bloc.add(NoteDeleteRequested(_note('둘')));
      await pumpEventQueue();
      repository.deletes.last.completeError(Exception('네트워크'));
      await pumpEventQueue();

      expect(_titles(bloc.state), ['하나', '둘', '셋']);
      expect(failures, ['회의록을 삭제하지 못했어요.']);
    });

    test('지우기 전에 보낸 조회가 늦게 와도 지운 회의록은 다시 끼어들지 않는다', () async {
      await loaded(['하나', '둘']);

      bloc.add(const NotesRequested());
      await pumpEventQueue();
      bloc.add(NoteDeleteRequested(_note('둘')));
      await pumpEventQueue();
      // 삭제 응답보다 먼저 온다. 삭제 전에 읽은 목록이라 지운 회의록이 들어 있다.
      repository.calls.last.complete([_note('하나'), _note('둘')]);
      await pumpEventQueue();

      expect(_titles(bloc.state), ['하나']);
    });

    test('지우는 사이 화면이 닫힌 뒤 실패해도 예외 없이 끝낸다', () async {
      await loaded(['하나', '둘']);

      bloc.add(NoteDeleteRequested(_note('둘')));
      await pumpEventQueue();
      // 로그아웃·세션 만료로 셸이 내려가 Bloc 이 닫힌다.
      final closing = bloc.close();
      await pumpEventQueue();
      repository.deletes.last.completeError(Exception('네트워크'));
      await closing;
      await pumpEventQueue();

      expect(failures, isEmpty);
    });
  });
}
