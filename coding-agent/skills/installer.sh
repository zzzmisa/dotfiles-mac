#!/usr/bin/env zsh
set -e

script_dir="${0:A:h}"

# Private専用の zzzmisa- スキルはPrivate用の非公開リポジトリから入れる
skill_names=(
  misa-gh-issue
  misa-gh-pr
  misa-improvement
  misa-merge-cleanup
  misa-orchestration
  misa-slide-compress
  misa-tts-narration
)
link_skill() {
  local skill_source="$1"
  local destination_root="$2"
  local skill_name="${skill_source:t}"
  local destination="$destination_root/$skill_name"

  mkdir -p "$destination_root"

  if [[ -L "$destination" ]]; then
    ln -sfn "$skill_source" "$destination"
    return
  fi

  if [[ -e "$destination" ]]; then
    local backup="${destination}.backup.$(date +%Y%m%d%H%M%S)"
    mv "$destination" "$backup"
    echo "Moved existing $destination to $backup"
  fi

  ln -s "$skill_source" "$destination"
}

missing_skills=()

if (( ${#skill_names[@]} == 0 )); then
  echo "❌ No agent skills registered in $script_dir/installer.sh" >&2
  exit 1
fi

for skill_name in "${skill_names[@]}"; do
  skill_source="$script_dir/$skill_name"
  if [[ ! -f "$skill_source/SKILL.md" ]]; then
    missing_skills+=("$skill_name")
    continue
  fi

  link_skill "$skill_source" "$HOME/.agents/skills"
  link_skill "$skill_source" "$HOME/.claude/skills"
done

if (( ${#missing_skills[@]} > 0 )); then
  echo "❌ Missing SKILL.md for: ${missing_skills[*]}" >&2
  exit 1
fi

echo "👍 Agent Skills setup is done! Linked ${#skill_names[@]} skill(s)."
