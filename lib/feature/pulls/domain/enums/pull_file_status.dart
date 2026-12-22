/// 파일 변경 상태. GitHub 의 나머지 상태(`copied`, `changed` 등)는 [other] 로 본다.
enum PullFileStatus { added, removed, modified, renamed, other }
