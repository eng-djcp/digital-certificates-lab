# Digital Certificates Lab: sends your evidence automatically after each command
# and shows the checker's verdict in the terminal. You never need to run git.

_lab_issue() {
  [ -n "$_LAB_ISSUE" ] || _LAB_ISSUE=$(cd "$LAB_ROOT" && gh issue list --state all --search "Digital Certificates Lab in:title" --json number --jq '.[0].number' 2>/dev/null)
  echo "$_LAB_ISSUE"
}

# Files that complete each step
_lab_step_files() {
  case "$1" in
    1) echo "step1-verify.txt" ;;
    2) echo "step2-subject.txt step2-issuer.txt step2-dates.txt step2-san.txt step2-fingerprint.txt" ;;
    3) echo "step3-trusted.txt step3-untrusted.txt step3-wrongname.txt" ;;
  esac
}

_lab_wait_verdict() {
  local step=$1 since=$2 issue body summary i
  issue=$(_lab_issue)
  if [ -z "$issue" ]; then
    printf '\033[1;33m   Open the Issues tab to see the result.\033[0m\n'; return
  fi
  printf '\033[1;36m⏳ Checking step %s' "$step"
  for i in {1..24}; do
    sleep 5; printf '.'
    body=$(gh api "repos/$GITHUB_REPOSITORY/issues/$issue/comments?since=$since" \
      --jq '[.[] | select(.user.login == "github-actions[bot]")] | last | .body // ""' 2>/dev/null)
    if [ -n "$body" ]; then
      summary=$(printf '%s' "$body" | sed -n 's/.*<!-- summary: \(.*\) -->.*/\1/p' | head -1)
      printf '\033[0m\n\n\033[1m%s\033[0m\n' "${summary:-New message from the lab checker.}"
      printf '   Explanation and next step: https://github.com/%s/issues/%s\n\n' "$GITHUB_REPOSITORY" "$issue"
      case "$summary" in ✅*) echo "$step" >> ~/.lab_done ;; esac
      return
    fi
  done
  printf '\033[0m\n   Still checking. Open https://github.com/%s/issues/%s in a minute.\n\n' "$GITHUB_REPOSITORY" "$issue"
}

_lab_sync() {
  local rc=$? files since step f complete
  [ -d "$LAB_ROOT/evidence" ] || return $rc
  [ -n "$(git -C "$LAB_ROOT" status --porcelain -- evidence)" ] || return $rc

  since=$(date -u +%Y-%m-%dT%H:%M:%SZ)
  git -C "$LAB_ROOT" add evidence >/dev/null 2>&1
  files=""
  while read -r f; do files="$files ${f##*/}"; done < <(git -C "$LAB_ROOT" diff --cached --name-only -- evidence)
  files=${files# }
  if git -C "$LAB_ROOT" commit -qm "Lab evidence: $files" >/dev/null 2>&1 && git -C "$LAB_ROOT" push -q >/dev/null 2>&1; then
    printf '\n\033[1;36m📤 Evidence saved and sent: %s\033[0m\n' "$files"
  else
    printf '\n\033[1;33m⚠️  The evidence could not be sent. Check your connection, then run any command again.\033[0m\n'
    return $rc
  fi

  # When a step's evidence is complete, wait for the checker's verdict
  for step in 1 2 3; do
    grep -qx "$step" ~/.lab_done 2>/dev/null && continue
    complete=yes
    for f in $(_lab_step_files "$step"); do [ -f "$LAB_ROOT/evidence/$f" ] || complete=no; done
    if [ "$complete" = yes ]; then _lab_wait_verdict "$step" "$since"; fi
    break
  done
  return $rc
}

case "$PROMPT_COMMAND" in *_lab_sync*) ;; *) PROMPT_COMMAND="_lab_sync${PROMPT_COMMAND:+; $PROMPT_COMMAND}" ;; esac
