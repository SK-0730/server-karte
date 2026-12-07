#!/usr/bin/env bash
# exe に入る他者の部品のライセンス文を集めて THIRD_PARTY_NOTICES.txt を作る。
# 部品（go.mod・package.json）を変えたら、app/ で実行し直してコミットする。
#   bash scripts/gen-notices.sh
# 前提：go と node があり、frontend/node_modules がある（npm install 済み）
set -euo pipefail
cd "$(dirname "$0")/.."

out=THIRD_PARTY_NOTICES.txt
lic_re='^(licen[cs]e|copying|notice|patents)'

section() { # $1=名前 $2=ディレクトリ
  local files
  files=$(ls "$2" | grep -iE "$lic_re" | sort || true)
  if [ -z "$files" ]; then
    echo "ライセンスファイルが見つからない：$1（$2）" >&2
    exit 1
  fi
  printf '\n%s\n%s\n' "================================================================================" "$1"
  for f in $files; do
    printf -- '--- %s ---\n\n' "$f"
    tr -d '\r' < "$2/$f"
    printf '\n'
  done
}

{
  echo "サーバーカルテ 第三者ソフトウェアのライセンス表示"
  echo "Third-party software notices"
  echo
  echo "このソフトウェアには、以下の第三者のソフトウェアが含まれています。"
  echo "各ソフトウェアの著作権表示とライセンスを、原文のまま記載します。"
  echo "（app/scripts/gen-notices.sh で自動生成）"

  section "Go (standard library and runtime) $(go env GOVERSION)" "$(go env GOROOT)"

  GOOS=windows GOARCH=amd64 go list -deps \
    -f '{{with .Module}}{{if not .Main}}{{.Path}} {{.Version}}|{{.Dir}}{{end}}{{end}}' . |
    sort -u |
    while IFS='|' read -r name dir; do
      section "$name" "$dir"
    done

  # 画面（frontend）：exe に入る本番用の部品だけ
  (cd frontend && npm ls --omit=dev --all --parseable) | tail -n +2 | sort -u |
    while read -r dir; do
      dir=$(cygpath -u "$dir" 2>/dev/null || echo "$dir")
      ver=$(node -p "require(process.argv[1]).version" "$(cygpath -w "$dir/package.json" 2>/dev/null || echo "$dir/package.json")")
      section "npm: ${dir##*node_modules/} $ver" "$dir"
    done
} > "$out"

echo "作成しました：app/$out"
