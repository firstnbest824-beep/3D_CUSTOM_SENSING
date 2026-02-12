#!/bin/bash
# ╔══════════════════════════════════════════════════════════════╗
# ║  Ralph Loop v2.0 — Nova Robotics Autonomous Agent          ║
# ║  Dual-Agent: Gemini (Writer) + DeepSeek-R1 70B (Reviewer)  ║
# ║  100% Local — No external CLI dependencies                  ║
# ╚══════════════════════════════════════════════════════════════╝
#
# Usage: ./ralph.sh [max_iterations] [--skip-backup] [--dry-run]

set -euo pipefail

# ─── Environment Variables ────────────────────────────────────
export OPENAI_API_BASE="${OPENAI_API_BASE:-http://localhost:8000/v1}"
export MODEL_NAME="${MODEL_NAME:-DeepSeek-R1-Distill-Llama-70B-Q4_K_M.gguf}"
export MAX_TOKENS="${MAX_TOKENS:-4096}"
export TEMPERATURE="${TEMPERATURE:-0.6}"

# ─── Paths ────────────────────────────────────────────────────
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "$SCRIPT_DIR/../.." && pwd)"
TASK_FILE="$PROJECT_ROOT/TASK.md"
PROGRESS_FILE="$SCRIPT_DIR/progress.txt"
BACKUP_ROOT="$HOME/wallpaper/backups"
LOG_DIR="$SCRIPT_DIR/logs"
GSD_TOOLS="$PROJECT_ROOT/tools/gsd/get-shit-done/bin/gsd-tools.js"

# ─── Parse Arguments ──────────────────────────────────────────
MAX_ITERATIONS=100
SKIP_BACKUP=false
DRY_RUN=false

while [[ $# -gt 0 ]]; do
  case $1 in
    --skip-backup) SKIP_BACKUP=true; shift ;;
    --dry-run)     DRY_RUN=true; shift ;;
    *)
      if [[ "$1" =~ ^[0-9]+$ ]]; then
        MAX_ITERATIONS="$1"
      fi
      shift
      ;;
  esac
done

# ─── Colors ───────────────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
CYAN='\033[0;36m'
MAGENTA='\033[0;35m'
BOLD='\033[1m'
NC='\033[0m'

# ─── Initialize ──────────────────────────────────────────────
mkdir -p "$LOG_DIR" "$BACKUP_ROOT"

if [ ! -f "$PROGRESS_FILE" ]; then
  cat > "$PROGRESS_FILE" << EOF
# Ralph Progress Log
Engine: DeepSeek-R1 70B (Local)
Started: $(date '+%Y-%m-%d %H:%M:%S')
---
EOF
fi

# ─── Utility Functions ────────────────────────────────────────

log() {
  local level="$1"; shift
  local ts
  ts=$(date '+%Y-%m-%d %H:%M:%S')
  echo -e "${CYAN}[$ts]${NC} ${BOLD}[$level]${NC} $*"
  echo "[$ts] [$level] $*" >> "$LOG_DIR/ralph_$(date +%Y%m%d).log"
}

die() {
  log "FATAL" "$*"
  exit 1
}

# ─── R1 Engine Direct Call (No MCP, No Claude) ────────────────
# Calls DeepSeek-R1 via the same vLLM endpoint the MCP bridge uses.
ask_r1() {
  local prompt="$1"
  local system_msg="${2:-너는 노바 로보틱스의 운영 실장 랄프(Ralph)다. 코드 리뷰어로서 비판적이고 정밀한 분석을 제공하라.}"
  local temp="${3:-$TEMPERATURE}"
  local max_tok="${4:-$MAX_TOKENS}"

  local payload
  payload=$(cat <<EOJSON
{
  "model": "$MODEL_NAME",
  "messages": [
    {"role": "system", "content": $(echo "$system_msg" | jq -Rs .)},
    {"role": "user",   "content": $(echo "$prompt" | jq -Rs .)}
  ],
  "temperature": $temp,
  "max_tokens": $max_tok
}
EOJSON
)

  local response
  response=$(curl -s -w "\n%{http_code}" \
    -X POST "$OPENAI_API_BASE/chat/completions" \
    -H "Content-Type: application/json" \
    -d "$payload" \
    --max-time 120 2>/dev/null) || {
    echo "ERROR: R1 엔진 연결 실패 (endpoint: $OPENAI_API_BASE)"
    return 1
  }

  local http_code
  http_code=$(echo "$response" | tail -1)
  local body
  body=$(echo "$response" | sed '$d')

  if [[ "$http_code" != "200" ]]; then
    echo "ERROR: R1 HTTP $http_code - $(echo "$body" | head -c 200)"
    return 1
  fi

  # Extract content, strip <think> blocks for clean output
  echo "$body" | jq -r '.choices[0].message.content // "빈 응답"' | sed 's/<think>.*<\/think>//g'
}

# ─── Health Check ─────────────────────────────────────────────
check_r1_health() {
  log "INFO" "R1 엔진 헬스 체크... ($OPENAI_API_BASE)"
  
  local status
  status=$(curl -s -o /dev/null -w "%{http_code}" \
    "$OPENAI_API_BASE/models" --max-time 5 2>/dev/null) || status="000"
  
  if [[ "$status" == "200" ]]; then
    log "INFO" "${GREEN}✅ R1 엔진 Online${NC} (모델: $MODEL_NAME)"
    return 0
  else
    log "ERROR" "${RED}❌ R1 엔진 Offline${NC} (HTTP: $status)"
    echo ""
    echo -e "${YELLOW}R1 서버를 먼저 시작하세요:${NC}"
    echo "  vllm serve $MODEL_NAME --port 8000"
    echo "  또는: llama-server -m $MODEL_NAME --port 8000"
    return 1
  fi
}

# ─── Backup Logic ─────────────────────────────────────────────
create_backup() {
  local iteration="$1"
  
  if [[ "$SKIP_BACKUP" == "true" ]]; then
    log "INFO" "백업 스킵 (--skip-backup)"
    return 0
  fi

  local backup_dir="$BACKUP_ROOT/ralph_iter_$(printf '%03d' "$iteration")_$(date +%Y%m%d_%H%M%S)"
  mkdir -p "$backup_dir"

  # Snapshot key files
  [ -f "$TASK_FILE" ] && cp "$TASK_FILE" "$backup_dir/"
  [ -f "$PROGRESS_FILE" ] && cp "$PROGRESS_FILE" "$backup_dir/"
  
  # Snapshot Android camera source
  local cam_src="$PROJECT_ROOT/android/app/src/main/kotlin/com/antigravity/scanner_app"
  if [ -d "$cam_src" ]; then
    cp -r "$cam_src" "$backup_dir/kotlin_snapshot/"
  fi
  
  # Snapshot Flutter lib
  if [ -d "$PROJECT_ROOT/lib" ]; then
    cp -r "$PROJECT_ROOT/lib" "$backup_dir/lib_snapshot/"
  fi

  # Snapshot server code if exists
  local server_dir="$PROJECT_ROOT/../drainage_server"
  if [ -d "$server_dir" ]; then
    cp -r "$server_dir" "$backup_dir/server_snapshot/"
  fi

  log "INFO" "💾 백업 완료 → $backup_dir"
}

# ─── TASK.md Parser ───────────────────────────────────────────
get_next_task() {
  if [ ! -f "$TASK_FILE" ]; then
    die "TASK.md를 찾을 수 없습니다: $TASK_FILE"
  fi

  # Find first uncompleted task: lines matching "- [ ]"
  local task_line
  task_line=$(grep -n '^\- \[ \]' "$TASK_FILE" | head -1) || true

  if [ -z "$task_line" ]; then
    echo "ALL_COMPLETE"
    return 0
  fi

  local line_num
  line_num=$(echo "$task_line" | cut -d: -f1)
  local task_text
  task_text=$(echo "$task_line" | cut -d: -f2- | sed 's/^- \[ \] //')

  echo "$line_num|$task_text"
}

mark_task_done() {
  local line_num="$1"
  
  # Replace "- [ ]" or "- [/]" with "- [x]" on the specific line
  sed -i -E "${line_num}s/- \\[( |\/)\\]/- [x]/" "$TASK_FILE"
  log "INFO" "✅ TASK.md Line $line_num 완료 표시"
}

mark_task_in_progress() {
  local line_num="$1"
  
  sed -i "${line_num}s/- \[ \]/- [\/]/" "$TASK_FILE"
}

# ─── Dual-Agent Workflow ──────────────────────────────────────
# Step 1: Gemini (this agent) generates code plan
# Step 2: R1 reviews it critically
# Step 3: If rejected 3 times, halt and notify

run_dual_agent_iteration() {
  local iteration="$1"
  local task_info="$2"
  local task_line_num
  task_line_num=$(echo "$task_info" | cut -d'|' -f1)
  local task_desc
  task_desc=$(echo "$task_info" | cut -d'|' -f2-)
  
  local rejection_count=0
  local MAX_REJECTIONS=3
  
  log "INFO" "🎯 작업 시작: $task_desc"
  mark_task_in_progress "$task_line_num"

  # ── Phase A: Gemini generates implementation plan ──
  local plan_prompt
  plan_prompt="다음 작업에 대한 구현 계획을 작성해줘.

## 작업
$task_desc

## 프로젝트 컨텍스트
- 프로젝트 루트: $PROJECT_ROOT
- 아키텍처: Flutter Clean Architecture + MVVM
- 카메라: Camera2 API (NativeCameraView.kt)
- 네트워킹: Dio (Flutter)
- 서버: FastAPI (Python) on RTX 5090

## 제약조건
- JPEG Quality 85%, 1920x1080
- 서버 응답 시간 < 500ms
- Dio 스트리밍 우선 (파일 기반 업로드 금지)

구현할 파일 목록과 각 파일의 핵심 변경사항을 명확히 나열해줘."

  log "INFO" "📝 [Writer] 구현 계획 생성 중..."
  local plan_response
  plan_response=$(ask_r1 "$plan_prompt" \
    "너는 시니어 안드로이드/Flutter 개발자다. Clean Architecture 패턴을 따르는 실용적인 구현 계획을 작성하라." \
    0.7) || {
    log "ERROR" "Writer 단계 실패"
    return 1
  }

  log "INFO" "📝 [Writer] 계획 생성 완료 (${#plan_response} chars)"

  # ── Phase B: R1 reviews the plan critically ──
  # 작업 유형 감지 (클라이언트 vs 서버)
  local task_domain="general"
  local review_criteria
  local system_role

  if echo "$task_desc" | grep -qiE "\.kt|\.dart|android|flutter|camera|upload|stream.*service|dio|client"; then
    task_domain="client"
    review_criteria="## 검토 기준 (클라이언트 작업)
1. Android 생명주기(Lifecycle) 호환성
2. 메모리 관리 — OOM 위험 여부
3. 네트워크 안정성 — 타임아웃, 오프라인 대응
4. Dio 스트리밍 효율성"
    system_role="너는 Android/Flutter 모바일 전문가다. GPU는 서버에서 처리하므로 클라이언트 GPU 가속은 요구하지 마라.

⚠️ 판정 원칙 (반드시 준수):
- REJECTED는 '런타임 크래시, 보안 취약점, 데이터 손실'을 유발하는 치명적 결함에만 사용하라.
- 코드 스타일, 모듈화, 디자인 패턴, 리팩토링 수준의 이슈는 절대 REJECTED 사유가 아니다.
- 이런 이슈는 APPROVED 판정 후 '개선사항'에 기록하라.
- 이것은 '구현 계획' 리뷰다. 완벽한 프로덕션 코드가 아니라 방향성이 맞는지를 판단하라.
- 의심스러우면 APPROVED하라."
  elif echo "$task_desc" | grep -qiE "server|fastapi|python|model|depth|volume|inference|gpu|5090|5080|midas"; then
    task_domain="server"
    review_criteria="## 검토 기준 (서버 작업)
1. RTX 5090/5080 GPU 활용 효율성
2. 추론 파이프라인 최적화
3. FastAPI 비동기 처리
4. GPU VRAM 메모리 관리"
    system_role="너는 GPU 최적화와 고성능 서버 전문가다. RTX 5090/5080 환경에서의 추론 효율성을 중심으로 검토하라.

⚠️ 판정 원칙 (반드시 준수):
- REJECTED는 '런타임 크래시, 보안 취약점, 데이터 손실, GPU OOM'을 유발하는 치명적 결함에만 사용하라.
- 코드 스타일, 모듈화, 디자인 패턴 이슈는 절대 REJECTED 사유가 아니다. APPROVED + 개선사항으로 기록하라.
- 이것은 '구현 계획' 리뷰다. 방향성이 맞으면 APPROVED하라.
- 의심스러우면 APPROVED하라."
  else
    review_criteria="## 검토 기준
1. 코드 품질 — 치명적 에러 처리 누락 여부
2. 아키텍처 정합성 — Clean Architecture 패턴 준수
3. 보안 — 입력 검증, 인증/인가"
    system_role="너는 시니어 소프트웨어 아키텍트다.

⚠️ 판정 원칙 (반드시 준수):
- REJECTED는 '런타임 크래시, 보안 취약점, 데이터 손실'을 유발하는 치명적 결함에만 사용하라.
- 코드 스타일, 모듈화, 싱글턴 vs DI, 파일 분리 등 리팩토링 수준의 지적은 REJECTED 사유가 아니다.
- 이런 이슈는 APPROVED 판정 후 '개선사항'에 기록하라.
- 이것은 '구현 계획' 리뷰다. 완벽한 코드가 아니라 방향성이 올바른지를 판단하라.
- 의심스러우면 APPROVED하라."
  fi

  log "INFO" "📋 [Reviewer] 작업 도메인: $task_domain"

  while [[ $rejection_count -lt $MAX_REJECTIONS ]]; do
    local review_prompt
    review_prompt="다음 구현 계획을 검토해줘.

## 구현 계획
$plan_response

$review_criteria

## 판정 기준
- **APPROVED**: 방향성이 올바르고 치명적 결함이 없는 경우. 개선 가능한 점은 '개선사항'에 기록.
- **REJECTED**: 런타임 크래시, 보안 취약점, 데이터 손실 등 치명적 결함이 있는 경우에만.

## 검토 형식
반드시 다음 형식으로 응답하라:
- 판정: APPROVED 또는 REJECTED
- 이유: (구체적인 기술적 근거)
- 개선사항: (향후 개선할 점, APPROVED여도 기록 가능)"

    log "INFO" "🔍 [Reviewer] R1 엔진 검토 중... (시도 $((rejection_count + 1))/$MAX_REJECTIONS)"
    local review_response
    review_response=$(ask_r1 "$review_prompt" \
      "$system_role" \
      0.3) || {
      log "ERROR" "Reviewer 단계 실패"
      return 1
    }

    # Check verdict
    if echo "$review_response" | grep -qi "APPROVED"; then
      log "INFO" "${GREEN}✅ [Reviewer] APPROVED${NC}"
      # ── Phase D: Implementation (Coder) ──
      log "INFO" "💻 [Coder] 실제 코드 생성 중..."
      local coder_prompt
      coder_prompt="다음 승인된 구현 계획을 바탕으로 실제 소스 코드를 작성하라.
반드시 다음 형식을 준수하라 (파일마다 하나의 블록):

<FILE path=\"relative/path/to/file\">
// 파일 내용 전체 (수정본)
</FILE>

## 구현 계획
$plan_response

## 현재 컨텍스트
$task_desc

반드시 텍스트 설명 없이 <FILE> 블록만 출력하라. 각 파일은 프로젝트 루트($PROJECT_ROOT) 기준의 상대 경로를 사용하라."

      local coder_response
      coder_response=$(ask_r1 "$coder_prompt" \
        "너는 숙련된 풀스택 개발자다. 승인된 계획에 따라 버그 없는 코드를 작성하라. 반드시 <FILE path=\"...\">...</FILE> 형식을 엄수하라." \
        0.2) || {
        log "ERROR" "Coder 단계 실패"
        return 1
      }

      # ── Phase E: Apply & Commit ──
      log "INFO" "💾 [Applier] 코드 적용 중..."
      local tmp_code_file="$LOG_DIR/coder_output_iter_${iteration}.txt"
      echo "$coder_response" > "$tmp_code_file"

      if python3 "$SCRIPT_DIR/code_applier.py" "$tmp_code_file" "$PROJECT_ROOT"; then
        log "INFO" "${GREEN}✅ 코드 적용 성공${NC}"
        
        # Git Commit
        local commit_msg="feat: [Iter $iteration] - $(echo "$task_desc" | head -c 50)"
        log "INFO" "📦 Git 커밋 중: $commit_msg"
        git add . >/dev/null 2>&1
        git commit -m "$commit_msg" >/dev/null 2>&1 || true

        # ── Phase F: Summarize Diff (Korean) ──
        log "INFO" "📝 [Reviewer] 변경 사항 요약 중 (한글)..."
        local diff_content
        diff_content=$(git diff HEAD~1 2>/dev/null | head -c 2000)
        
        local summary_prompt
        summary_prompt="다음 Git Diff 내용을 분석하여 어떤 파일의 어느 부분이 바뀌었는지 한글로 간결하게 요약해줘.
사용자가 한눈에 파악할 수 있도록 불렛포인트 형식으로 작성하라.

## Git Diff
$diff_content"

        local diff_summary
        diff_summary=$(ask_r1 "$summary_prompt" \
          "너는 코드 리뷰 전문가다. 변경 사항을 친절하고 명확하게 한글로 요약하라." \
          0.3)
        
        echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
        echo -e "${BOLD}📋 [Diff 요약]${NC}"
        echo -e "$diff_summary"
        echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"

        # Log to progress file
        {
          echo "### Diff 요약 (한글):"
          echo "$diff_summary"
          echo "---"
        } >> "$PROGRESS_FILE"
      else
        log "ERROR" "코드 적용 실패"
        return 1
      fi

      # Mark task as complete
      mark_task_done "$task_line_num"
      return 0
    else
      rejection_count=$((rejection_count + 1))
      log "WARN" "${YELLOW}❌ [Reviewer] REJECTED ($rejection_count/$MAX_REJECTIONS)${NC}"
      log "WARN" "사유: $(echo "$review_response" | head -5)"

      # If not max rejections yet, ask Writer to revise
      if [[ $rejection_count -lt $MAX_REJECTIONS ]]; then
        log "INFO" "🔄 [Writer] 리뷰 피드백 반영 중..."
        local revision_prompt
        revision_prompt="이전 계획이 다음 이유로 거절되었습니다:
$review_response

원래 작업: $task_desc
원래 계획: $plan_response

거절 사유를 반영하여 수정된 계획을 작성해줘."

        plan_response=$(ask_r1 "$revision_prompt" \
          "너는 시니어 개발자다. 리뷰어의 피드백을 정확히 반영하여 수정된 구현 계획을 작성하라." \
          0.5) || {
          log "ERROR" "Revision 단계 실패"
          return 1
        }
      fi
    fi
  done

  # ── 3-Strike Halt ──
  log "ERROR" "${RED}🚨 3회 연속 반려! 작업 중단.${NC}"
  
  # Log the failure
  {
    echo ""
    echo "## $(date '+%Y-%m-%d %H:%M:%S') - Iteration $iteration [HALTED]"
    echo "### Task: $task_desc"
    echo "### Status: 3회 연속 반려로 중단"
    echo "### Last Review:"
    echo "$review_response" | head -30
    echo "---"
  } >> "$PROGRESS_FILE"

  # Send alert (Slack webhook placeholder)  
  local slack_webhook="${SLACK_WEBHOOK_URL:-}"
  if [ -n "$slack_webhook" ]; then
    local alert_payload
    alert_payload=$(cat <<EOSLACK
{
  "text": "🚨 *Ralph Loop 중단!*\nIteration: $iteration\nTask: $task_desc\nReason: 3회 연속 R1 반려\nLog: $PROGRESS_FILE"
}
EOSLACK
)
    curl -s -X POST "$slack_webhook" \
      -H "Content-Type: application/json" \
      -d "$alert_payload" >/dev/null 2>&1 || true
    log "INFO" "📢 Slack 알림 전송 완료"
  else
    log "WARN" "SLACK_WEBHOOK_URL 미설정 — Slack 알림 스킵"
  fi

  return 1
}

# ─── Server Interface Check ──────────────────────────────────
check_server_interface() {
  local fastapi_url="${FASTAPI_SERVER_URL:-http://localhost:8080}"
  
  log "INFO" "🔌 FastAPI 서버 인터페이스 체크 ($fastapi_url)..."
  
  local status
  status=$(curl -s -o /dev/null -w "%{http_code}" \
    "$fastapi_url/docs" --max-time 3 2>/dev/null) || status="000"
  
  if [[ "$status" == "200" ]]; then
    log "INFO" "${GREEN}✅ FastAPI 서버 Online${NC}"
  else
    log "WARN" "${YELLOW}⚠️  FastAPI 서버 Offline (비차단)${NC}"
  fi
}

# ─── GSD Integration ──────────────────────────────────────────
run_gsd_verify() {
  if [ ! -f "$GSD_TOOLS" ]; then
    log "WARN" "GSD 도구 미설치 — 검증 스킵"
    return 0
  fi

  log "INFO" "🔍 [GSD] 일관성 검증 중..."
  local gsd_result
  gsd_result=$(node "$GSD_TOOLS" validate consistency 2>&1) || true

  if echo "$gsd_result" | grep -qi "error\|fail"; then
    log "WARN" "${YELLOW}⚠️  [GSD] 일관성 경고 발견${NC}"
    echo "$gsd_result" | head -10
    return 1
  else
    log "INFO" "${GREEN}✅ [GSD] 검증 통과${NC}"
    return 0
  fi
}

gsd_progress_check() {
  if [ ! -f "$GSD_TOOLS" ]; then
    return 0
  fi

  local progress
  progress=$(node "$GSD_TOOLS" progress bar 2>/dev/null) || true
  if [ -n "$progress" ]; then
    log "INFO" "📊 [GSD] $progress"
  fi
}

# ═══════════════════════════════════════════════════════════════
# ║                    MAIN EXECUTION LOOP                      ║
# ═══════════════════════════════════════════════════════════════

echo ""
echo -e "${MAGENTA}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${MAGENTA}║${NC}  ${BOLD}Ralph Loop v2.0${NC} — Nova Robotics Autonomous Agent          ${MAGENTA}║${NC}"
echo -e "${MAGENTA}║${NC}  Dual-Agent: Gemini (Writer) + DeepSeek-R1 70B (Reviewer)  ${MAGENTA}║${NC}"
echo -e "${MAGENTA}║${NC}  Engine : ${CYAN}$MODEL_NAME${NC}"
echo -e "${MAGENTA}║${NC}  Server : ${CYAN}$OPENAI_API_BASE${NC}"
echo -e "${MAGENTA}║${NC}  Max Iterations: ${CYAN}$MAX_ITERATIONS${NC}"
echo -e "${MAGENTA}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# Pre-flight checks
check_r1_health || die "R1 엔진을 시작한 후 다시 실행하세요."

if [[ "$DRY_RUN" == "true" ]]; then
  log "INFO" "🧪 드라이 런 모드 — R1 연결 확인 완료, 종료합니다."
  exit 0
fi

# Optional: Check FastAPI server
check_server_interface

log "INFO" "🚀 루프 시작 (최대 $MAX_ITERATIONS 회차)"
echo ""

HALTED=false

for i in $(seq 1 "$MAX_ITERATIONS"); do
  echo ""
  echo -e "${BOLD}═══════════════════════════════════════════════════════════════${NC}"
  echo -e "  ${CYAN}Ralph Iteration $i of $MAX_ITERATIONS${NC}"
  echo -e "${BOLD}═══════════════════════════════════════════════════════════════${NC}"

  # Step 1: Read TASK.md and find next task
  task_info=$(get_next_task)
  
  if [[ "$task_info" == "ALL_COMPLETE" ]]; then
    log "INFO" "${GREEN}🎉 모든 작업 완료!${NC}"
    echo "<promise>COMPLETE</promise>"
    
    {
      echo ""
      echo "## $(date '+%Y-%m-%d %H:%M:%S') - ALL COMPLETE"
      echo "총 $((i - 1))회 반복 후 모든 마일스톤 완료."
      echo "---"
    } >> "$PROGRESS_FILE"
    
    exit 0
  fi

  # Step 2: Create backup
  create_backup "$i"

  # Step 3: Run dual-agent workflow
  if ! run_dual_agent_iteration "$i" "$task_info"; then
    HALTED=true
    log "ERROR" "Iteration $i 에서 중단됨. 루프를 종료합니다."
    break
  fi

  log "INFO" "Iteration $i 완료. 다음 반복까지 3초 대기..."
  sleep 3
done

echo ""
if [[ "$HALTED" == "true" ]]; then
  echo -e "${RED}Ralph Loop가 에러로 인해 중단되었습니다.${NC}"
  echo "로그: $LOG_DIR/"
  echo "진행상황: $PROGRESS_FILE"
  exit 1
else
  echo -e "${YELLOW}Ralph Loop가 최대 반복 횟수($MAX_ITERATIONS)에 도달했습니다.${NC}"
  echo "로그: $LOG_DIR/"
  echo "진행상황: $PROGRESS_FILE"
  exit 0
fi
