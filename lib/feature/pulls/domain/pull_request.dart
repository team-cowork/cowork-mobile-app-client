import 'package:equatable/equatable.dart';

/// 프로젝트에 연결된 GitHub 저장소의 열린 PR 하나.
class PullRequest extends Equatable {
  const PullRequest({
    required this.number,
    required this.title,
    required this.author,
    required this.draft,
    required this.labels,
    required this.htmlUrl,
    required this.createdAt,
  });

  final int number;
  final String title;

  /// 작성자 GitHub 사용자명.
  final String author;

  /// 초안 PR 인지. 상세 응답에는 없어 목록 값을 상세 화면까지 넘긴다.
  final bool draft;
  final List<String> labels;
  final String htmlUrl;

  /// 화면에 보일 만든 시각.
  final String createdAt;

  @override
  List<Object?> get props => [
    number,
    title,
    author,
    draft,
    labels,
    htmlUrl,
    createdAt,
  ];
}
