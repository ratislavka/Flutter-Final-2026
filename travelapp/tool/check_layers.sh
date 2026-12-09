#!/usr/bin/env bash
set -euo pipefail

violations=()
while IFS= read -r file; do
  case "$file" in
    lib/core/api/*|lib/features/*/data/*_repository.dart) ;;
    *) violations+=("$file") ;;
  esac
done < <(grep -rl --include='*.dart' 'package:http' lib || true)

if ((${#violations[@]} > 0)); then
  printf 'package:http is not allowed in:\n' >&2
  printf '  %s\n' "${violations[@]}" >&2
  exit 1
fi

unexpected_env=$(grep -rl --include='*.dart' 'fromEnvironment' lib | grep -v '^lib/core/env.dart$' || true)
if [[ -n "$unexpected_env" ]]; then
  printf 'fromEnvironment is only allowed in lib/core/env.dart:\n%s\n' "$unexpected_env" >&2
  exit 1
fi