#!/usr/bin/env bash
# Publish the SDKs from this machine, for when the Release workflow can't.
#
#   tools/release/publish-local.sh npm      # needs `npm login` first
#   tools/release/publish-local.sh python   # needs a PyPI token (TWINE_PASSWORD)
#   tools/release/publish-local.sh dotnet   # needs NUGET_API_KEY
#   tools/release/publish-local.sh go       # pushes go/ to watchup-go-sdk and tags it
#
# Each step skips anything the registry already has at this version, so it is
# safe to run again after a failure.
set -euo pipefail
cd "$(dirname "$0")/../.."

node tools/release/check-versions.mjs >/dev/null

case "${1:-}" in
  npm)
    npm whoami >/dev/null 2>&1 || { echo "Run 'npm login' first."; exit 1; }
    npm run build
    # Dependencies first: react, nextjs and svelte peer on browser and node.
    for dir in browser node react nextjs svelte react-native mcp create-watchup; do
      name=$(node -p "require('./$dir/package.json').name")
      version=$(node -p "require('./$dir/package.json').version")
      if [ "$(npm view "$name@$version" version 2>/dev/null)" = "$version" ]; then
        echo "= $name@$version already published"
      else
        # browser, react and svelte have stray 1.0.x versions from April 2026;
        # 0.x is the real line, so name the tag or npm refuses.
        npm publish -w "$dir" --access public --tag latest
        echo "+ $name@$version"
      fi
    done
    ;;
  python)
    version=$(sed -n 's/^version = "\(.*\)"/\1/p' python/pyproject.toml)
    if curl -fsS "https://pypi.org/pypi/watchup/$version/json" >/dev/null 2>&1; then
      echo "= watchup $version already on PyPI"; exit 0
    fi
    tmp=$(mktemp -d)
    python3 -m venv "$tmp/venv"
    "$tmp/venv/bin/pip" -q install build twine
    (cd python && rm -rf dist && "$tmp/venv/bin/python" -m build)
    TWINE_USERNAME="${TWINE_USERNAME:-__token__}" "$tmp/venv/bin/twine" upload python/dist/*
    ;;
  dotnet)
    : "${NUGET_API_KEY:?Set NUGET_API_KEY}"
    rm -rf dotnet/out
    dotnet pack dotnet/Watchup/Watchup.csproj -c Release -o dotnet/out
    dotnet nuget push dotnet/out/*.nupkg --api-key "$NUGET_API_KEY" \
      --source https://api.nuget.org/v3/index.json --skip-duplicate
    ;;
  go)
    version="v$(sed -n 's/.*SDKVersion = "\(.*\)"/\1/p' go/watchup.go)"
    remote=https://github.com/tomurashigaraki22/watchup-go-sdk.git
    if git ls-remote --tags "$remote" "refs/tags/$version" | grep -q .; then
      echo "= watchup-go-sdk $version already tagged"; exit 0
    fi
    git branch -D go-release >/dev/null 2>&1 || true
    git subtree split --prefix go -b go-release
    # The mirror's main has its own history, so only the tag goes up: Go needs just the tag.
    git push "$remote" "go-release:refs/tags/$version"
    echo "+ watchup-go-sdk $version"
    ;;
  *)
    sed -n '2,10p' "$0"; exit 1 ;;
esac
