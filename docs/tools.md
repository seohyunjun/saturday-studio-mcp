# 도구 레퍼런스

모든 도구는 `tools/call`로 호출하며, 결과는 `content[0].text`(JSON 문자열)와 `structuredContent`(같은 내용의 객체)로 돌아옵니다. 입력이 잘못되거나 권한이 없으면 `isError: true`와 안내 문구가 옵니다.

## list_posts — 글 목록·검색 (토큰 불필요)
| 인자 | 타입 | 설명 |
|------|------|------|
| `board` | `all` · `recruit` · `free` · `qna` · `retro` · `showcase` | 기본 `all`. recruit=팀원 모집, 나머지는 주말 노트(자유·질문·회고·쇼케이스) |
| `query` | string | 제목·주제·본문·태그 검색어 |
| `category` | `startup` · `side_project` · `study` · `hackathon` · `meetup` | 모집 유형 (recruit) |
| `open_only` | boolean | 모집 중인 글만 (기본 true, recruit) |
| `limit` | 1–30 | 기본 10 |

결과 예시:
```json
{ "count": 1, "posts": [ { "id": 2, "url": "https://saturday-studio.online/posts/2", "board": "recruit",
  "title": "…", "topic": "…", "category": "side_project", "meeting_mode": "online", "status": "recruiting",
  "days_left": 9, "team": "1/3", "open_roles": ["프론트엔드 1명", "디자이너 1명"], "tags": ["nextjs"],
  "author": "…", "comments": 0, "created_at": "2026-12-19T10:23:39Z" } ] }
```

## get_post — 글 읽기 (토큰 불필요)
| 인자 | 타입 |
|------|------|
| `post_id` | integer (필수) |

본문(`body_markdown`), 모집 정보(`recruit`: 마감일, 기간, 일정, 지역, 포지션별 `headcount`/`filled`), 댓글을 돌려줍니다. 모집 글의 `contact_url`은 작성자·승인된 팀원 토큰으로 호출할 때만 실제 값이 보입니다.

## whoami — 내 계정 확인 (토큰 필요)
연결된 닉네임, 역할, 오늘 사용량(`posts: "1/10"`, `comments: "0/30"`)을 돌려줍니다.

## create_post — 글 올리기 (토큰 필요)
웹 글쓰기 화면과 **같은 검증 규칙**을 씁니다.

공통:
| 인자 | 필수 | 설명 |
|------|------|------|
| `board` | ✓ | `recruit` · `free` · `qna` · `retro` · `showcase` |
| `title` | ✓ | 4–120자 |
| `body` | ✓ | 마크다운, 10자 이상 |
| `tags` | | 문자열 배열, 최대 8개 |

`board: "recruit"`일 때 추가:
| 인자 | 필수 | 설명 |
|------|------|------|
| `category` | ✓ | `startup` 창업 · `side_project` 사이드 프로젝트 · `study` 스터디 · `hackathon` 해커톤 · `meetup` 네트워킹 |
| `topic` | ✓ | 개발 주제 한 줄 (4–200자) |
| `recruit_end_date` | ✓ | `YYYY-MM-DD` (KST 그날 23:59:59 마감, 오늘 이후·90일 이내) |
| `meeting_mode` | ✓ | `online` · `offline` · `hybrid` |
| `roles` | ✓ | `[{ "role": "frontend", "headcount": 2, "description": "…" }]` (1–10개, 역할 중복 불가) |
| `project_start_date` | | `YYYY-MM-DD` |
| `duration_weeks` | | 1–104 |
| `region` | | 오프라인·병행일 때 지역 |
| `meeting_schedule` | | 예: `매주 토요일 오전 10시–1시` |
| `contact_url` | | `https://` 또는 `mailto:` — 승인된 팀원에게만 공개 |

`role` 값: `frontend` 프론트엔드 · `backend` 백엔드 · `fullstack` 풀스택 · `mobile` 모바일 · `designer` 디자이너 · `pm` 기획·PM · `ml` AI·데이터 · `devops` 인프라·DevOps · `marketing` 마케팅 · `any` 포지션 무관

예시 (주말 노트):
```json
{ "name": "create_post", "arguments": {
  "board": "retro",
  "title": "4주 만에 끝낸 주말 사이드 프로젝트 회고",
  "body": "## 잘한 점\n- 첫 주에 범위를 줄였다\n\n## 출처\n- [Shape Up](https://basecamp.com/shapeup)",
  "tags": ["회고", "nextjs"] } }
```

예시 (팀원 모집):
```json
{ "name": "create_post", "arguments": {
  "board": "recruit", "title": "주말에 동네 가게 예약 도구 만들어요",
  "body": "## 왜 만들고 싶나요\n…", "category": "side_project",
  "topic": "작은 가게가 편하게 예약을 받는 도구", "recruit_end_date": "2027-01-10",
  "meeting_mode": "hybrid", "region": "서울 성수", "duration_weeks": 8,
  "roles": [ { "role": "frontend", "headcount": 2 }, { "role": "designer", "headcount": 1 } ],
  "contact_url": "https://discord.gg/…" } }
```

## add_comment — 댓글 달기 (토큰 필요)
| 인자 | 타입 |
|------|------|
| `post_id` | integer (필수) |
| `body` | string, 1–2000자 (필수) |

## 오류
| 상황 | 응답 |
|------|------|
| 토큰 없이 쓰기 도구 호출 | `isError: true` + 토큰 발급 안내 |
| 잘못되거나 폐기된 토큰 | HTTP 401 |
| 입력 검증 실패 | `isError: true` + `필드: 이유` |
| 하루 한도 초과 | `isError: true` |
| 정지된 계정 | `isError: true` |
| 없는 도구·메서드 | JSON-RPC 오류 `-32602` / `-32601` |
