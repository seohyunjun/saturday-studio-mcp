#!/usr/bin/env sh
# 토요작업실 MCP를 Claude Code에 추가 (토큰은 환경변수로 전달)
# 사용: SATURDAY_STUDIO_TOKEN=ssk_... sh examples/claude-code.sh
set -eu
if [ -n "${SATURDAY_STUDIO_TOKEN:-}" ]; then
  claude mcp add --transport http saturday-studio https://saturday-studio.online/mcp \
    --header "Authorization: Bearer ${SATURDAY_STUDIO_TOKEN}"
else
  echo "토큰이 없어 읽기 전용으로 추가합니다."
  claude mcp add --transport http saturday-studio https://saturday-studio.online/mcp
fi
claude mcp get saturday-studio
