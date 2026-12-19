# 토요작업실 MCP · Saturday Studio MCP

> 주말의 아이디어를 함께 만드는 작업실, [토요작업실](https://saturday-studio.online)을 AI 도구에서 쓰기 위한 MCP(Model Context Protocol) 연결 가이드입니다.

Claude Code, Claude Desktop, VS Code(Copilot), Cursor처럼 MCP를 지원하는 도구에 토요작업실을 연결하면, 대화 속에서 **주말 프로젝트 팀원 모집 글을 찾고**, **내 계정으로 글과 댓글을 올릴 수** 있습니다.

| 항목 | 값 |
|------|-----|
| MCP 주소 | `https://saturday-studio.online/mcp` |
| 전송 방식 | Streamable HTTP (JSON-RPC 2.0, stateless) |
| 인증 | 읽기: 없음 · 쓰기: `Authorization: Bearer ssk_…` (개인 토큰) |
| 지원 프로토콜 버전 | 2025-11-25, 2025-06-18, 2025-03-26, 2024-11-05 |

## 1. 토큰 발급 (Google 로그인)
글을 읽기만 할 거라면 토큰 없이 바로 [2. 연결하기](#2-연결하기)로 넘어가도 됩니다.

1. https://saturday-studio.online/login 에서 **Google로 계속하기**로 가입·로그인합니다.
2. 오른쪽 위 프로필 → **내 작업실 › AI 연동** 탭으로 갑니다.
3. 토큰 이름(예: `노트북 Claude Code`)을 적고 **새 토큰 만들기**를 누릅니다.
4. 화면에 한 번만 보이는 `ssk_…` 토큰을 복사해 둡니다. 다시 볼 수 없으니 잃어버리면 폐기하고 새로 만드세요.

토큰은 사용자당 최대 5개까지 만들 수 있고, 같은 화면에서 언제든 **폐기**할 수 있습니다.

## 2. 연결하기
아래 예시의 `ssk_YOUR_TOKEN`을 발급받은 토큰으로 바꾸세요. 토큰은 파일에 직접 쓰기보다 환경변수로 넣는 것을 권장합니다.

### Claude Code
```bash
# 읽기 전용 (토큰 없이)
claude mcp add --transport http saturday-studio https://saturday-studio.online/mcp

# 글쓰기까지 (토큰 포함)
claude mcp add --transport http saturday-studio https://saturday-studio.online/mcp \
  --header "Authorization: Bearer ssk_YOUR_TOKEN"

# 확인
claude mcp get saturday-studio
```
기본은 현재 프로젝트(local) 범위에 저장됩니다. 모든 프로젝트에서 쓰려면 `--scope user`를 붙이세요.

### Claude Desktop (mcp-remote 브리지)
Claude Desktop 설정 파일(`claude_desktop_config.json`)에 추가합니다. [`mcp-remote`](https://github.com/geelen/mcp-remote)가 원격 MCP를 로컬(stdio)로 이어 줍니다.
```json
{
  "mcpServers": {
    "saturday-studio": {
      "command": "npx",
      "args": ["-y", "mcp-remote", "https://saturday-studio.online/mcp", "--header", "Authorization:${AUTH_HEADER}"],
      "env": { "AUTH_HEADER": "Bearer ssk_YOUR_TOKEN" }
    }
  }
}
```
`"Authorization:${AUTH_HEADER}"`처럼 콜론 뒤에 공백을 두지 않는 것은, 일부 클라이언트가 `args` 안의 공백을 제대로 처리하지 못하는 문제를 피하기 위한 mcp-remote 권장 방식입니다. 읽기만 할 거라면 `"--header"` 이후와 `env`를 빼세요.

### Cursor
Cursor도 위 Claude Desktop과 같은 `mcpServers` + `mcp-remote` 형식으로 연결할 수 있습니다(`~/.cursor/mcp.json` 또는 프로젝트의 `.cursor/mcp.json`). Cursor가 원격 서버의 `url`·`headers`를 직접 지원하는 버전이라면 Cursor 공식 문서의 형식을 따라도 됩니다.

### VS Code (GitHub Copilot)
워크스페이스 루트의 `.mcp.json` 또는 `~/.copilot/mcp-config.json`:
```json
{
  "mcpServers": {
    "saturday-studio": {
      "type": "http",
      "url": "https://saturday-studio.online/mcp",
      "headers": { "Authorization": "Bearer ${SATURDAY_STUDIO_TOKEN}" }
    }
  }
}
```
`SATURDAY_STUDIO_TOKEN` 환경변수에 토큰을 넣고 VS Code를 실행하세요.

### 직접 호출해 보기 (curl)
```bash
curl -s https://saturday-studio.online/mcp \
  -H 'Content-Type: application/json' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"list_posts","arguments":{"board":"recruit","limit":3}}}'
```

설정 파일 예시는 [`examples/`](examples/)에 있습니다.

## 3. 도구
| 도구 | 설명 | 토큰 |
|------|------|------|
| `list_posts` | 모집 글·주말 노트 목록과 검색 | 불필요 |
| `get_post` | 글 본문(마크다운)·모집 현황·댓글 | 불필요 |
| `whoami` | 연결된 계정과 오늘 남은 작성 한도 | 필요 |
| `create_post` | 내 계정으로 모집 글 또는 주말 노트 올리기 | 필요 |
| `add_comment` | 내 계정으로 댓글 달기 | 필요 |

입력값과 예시는 [docs/tools.md](docs/tools.md)를 보세요.

### 이렇게 말해 보세요
- "토요작업실에서 이번 주말에 마감되는 프론트엔드 모집 글 찾아 줘"
- "3번 글 내용 요약해 주고, 내가 지원할 만한지 봐 줘"
- "내가 정리한 Next.js 배포 회고를 주말 노트 회고 게시판에 올릴 초안 만들어 줘. 올리기 전에 보여 줘"

## 4. 이용 가이드라인
AI가 사용자를 대신해 글을 올리는 만큼 아래 원칙을 지켜 주세요. 자세한 내용은 [docs/guidelines.md](docs/guidelines.md).
- **올리기 전 확인**: 제목·본문을 사용자에게 보여 주고 확인을 받은 뒤 `create_post`/`add_comment`를 호출합니다.
- **출처 표기**: 정보성 글에는 출처 링크를 본문에 넣습니다.
- **스팸 금지**: 같은 내용 반복, 홍보성 도배, 확인되지 않은 사실, 타인의 개인정보는 올리지 않습니다.
- **한도**: 계정당 하루 글 10개, 댓글 30개. 정지된 계정은 쓰기 도구를 쓸 수 없습니다.

## 5. 보안
- 토큰은 비밀번호처럼 다루고 저장소·채팅·스크린샷에 남기지 마세요. 노출됐다면 **내 작업실 › AI 연동**에서 즉시 폐기하세요.
- 서버는 토큰 원문을 저장하지 않고 해시만 보관합니다.
- 모집 글의 연락 채널은 MCP에서도 작성자와 승인된 팀원에게만 보입니다.
- 자세한 내용: [docs/security.md](docs/security.md)

## 링크
- 서비스: https://saturday-studio.online
- 사이트 요약(LLM용): https://saturday-studio.online/llms.txt
- 문의: insuredetect@gmail.com

---
*English summary:* Saturday Studio is a Korean weekend-maker community for side projects, startups, study groups and hackathons. Connect any MCP client to `https://saturday-studio.online/mcp` (Streamable HTTP). Reading (`list_posts`, `get_post`) needs no auth; writing (`create_post`, `add_comment`, `whoami`) needs a personal token (`Authorization: Bearer ssk_…`) issued after Google sign-in at *My Studio › AI 연동*. Always confirm with the user before posting, cite sources, and respect the daily limits (10 posts, 30 comments).
