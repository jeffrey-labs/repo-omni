#!/usr/bin/env bash
# RepoOmni Phase-0 Reconnaissance Script
# Language-agnostic, zero-dependency (bash + standard Unix + optional git).
# Produces a compact, bounded Markdown fingerprint of any repository.

set -eu

TARGET_DIR="${1:-.}"
if [ ! -d "$TARGET_DIR" ]; then
  echo "Error: directory not found: $TARGET_DIR" >&2
  exit 1
fi

cd "$TARGET_DIR"
REPO_ROOT="$(pwd)"
REPO_NAME="$(basename "$REPO_ROOT")"

# Common noise directories to prune in non-git fallback scans
PRUNE_REGEX='^\./(\.git|node_modules|vendor|dist|build|out|target|\.next|\.nuxt|\.venv|venv|__pycache__|\.mypy_cache|\.pytest_cache|\.cache|\.idea|\.vscode|coverage|tmp|\.terraform)(/|$)'

is_git_repo() {
  git rev-parse --is-inside-work-tree >/dev/null 2>&1
}

list_files() {
  if is_git_repo; then
    git ls-files --cached --others --exclude-standard
  else
    find . -maxdepth 6 -type f \
      | { grep -Ev "$PRUNE_REGEX" || true; } \
      | sed 's|^\./||'
  fi
}

echo "# RepoOmni Recon Fingerprint: \`$REPO_NAME\`"
echo ""

# ---------------------------------------------------------------------------
# 1. Basic Metadata & Language Breakdown
# ---------------------------------------------------------------------------
echo "## 1. Repository Overview"
echo "- **Path**: \`$REPO_ROOT\`"

ALL_FILES="$(list_files)"
TOTAL_FILES="$(printf '%s\n' "$ALL_FILES" | grep -c . || true)"
echo "- **Tracked/Scanned Files**: $TOTAL_FILES"

if is_git_repo; then
  BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null || echo 'detached')"
  COMMIT_COUNT="$(git rev-list --count HEAD 2>/dev/null || echo '0')"
  IS_SHALLOW="$(git rev-parse --is-shallow-repository 2>/dev/null || echo 'false')"
  echo "- **Git Branch**: \`$BRANCH\` | **Commits**: $COMMIT_COUNT | **Shallow**: $IS_SHALLOW"
else
  echo "- **Git**: not a git repository"
fi

echo ""
echo "### File Distribution (Top 12 Extensions)"
printf '%s\n' "$ALL_FILES" \
  | awk -F/ '{
      name = $NF
      if (index(name, ".") > 1) {
        n = split(name, parts, ".")
        ext = "." tolower(parts[n])
      } else {
        ext = "(no-ext)"
      }
      counts[ext]++
    }
    END {
      for (e in counts) printf "%d\t%s\n", counts[e], e
    }' \
  | sort -rn \
  | head -n 12 \
  | awk '{ printf "- `%s`: %s files\n", $2, $1 }'

# ---------------------------------------------------------------------------
# 2. Directory Skeleton (All Depth 1 + Depth 2 Directories, bounded)
# ---------------------------------------------------------------------------
echo ""
echo "## 2. Directory Skeleton"
echo "### Top-Level Entries (Depth 1)"
echo '```text'
find . -maxdepth 1 -mindepth 1 \
  | { grep -Ev "$PRUNE_REGEX" || true; } \
  | sed 's|^\./||' \
  | sort \
  | head -n 60
echo '```'

echo ""
echo "### Subdirectories (Depth 2, Directories Only, max 6 per top-level dir)"
echo '```text'
find . -maxdepth 2 -mindepth 2 -type d \
  | { grep -Ev "$PRUNE_REGEX" || true; } \
  | sed 's|^\./||' \
  | sort \
  | awk -F/ '{ if (++seen[$1] <= 6) print }' \
  | head -n 90
echo '```'

# ---------------------------------------------------------------------------
# 3. Build, Runtime, Docs & CI Manifests
# ---------------------------------------------------------------------------
echo ""
echo "## 3. Build, Runtime & CI Manifests"
CORE_MANIFESTS="$(printf '%s\n' "$ALL_FILES" | grep -Ei \
  '(^|/)(README[^/]*|CONTRIBUTING[^/]*|ARCHITECTURE[^/]*|CHANGELOG[^/]*|Makefile|GNUmakefile|Kbuild|Kconfig|Justfile|Taskfile\.ya?ml|Dockerfile[^/]*|docker-compose[^/]*\.ya?ml|compose\.ya?ml|package\.json|pnpm-workspace\.yaml|turbo\.json|nx\.json|tsconfig\.json|Cargo\.toml|go\.mod|go\.work|pyproject\.toml|setup\.py|setup\.cfg|requirements[^/]*\.txt|Pipfile|pom\.xml|build\.gradle(\.kts)?|settings\.gradle(\.kts)?|CMakeLists\.txt|meson\.build|BUILD(\.bazel)?|WORKSPACE(\.bazel)?|flake\.nix|shell\.nix|Gemfile|composer\.json|mix\.exs|pubspec\.yaml|Package\.swift|Procfile|fly\.toml|vercel\.json|netlify\.toml)$' \
  | { grep -Ev '(^|/)(test|tests|fixtures|examples|Documentation|documentation|docs|node_modules)/' || true; } \
  | awk -F/ '{ if (NF == 1 || ++seen[$1] <= 8) print }' \
  | sort | head -n 50 || true)"

if [ -n "$CORE_MANIFESTS" ]; then
  printf '%s\n' "$CORE_MANIFESTS" | awk '{ printf "- `%s`\n", $0 }'
else
  echo "- (No standard project manifests detected)"
fi

CI_WORKFLOWS="$(printf '%s\n' "$ALL_FILES" | grep -Ei '^\.github/workflows/[^/]+\.ya?ml$|^\.gitlab-ci\.yml$' | sort || true)"
if [ -n "$CI_WORKFLOWS" ]; then
  CI_COUNT="$(printf '%s\n' "$CI_WORKFLOWS" | grep -c . || true)"
  echo ""
  echo "**CI Workflows ($CI_COUNT total, showing up to 12):**"
  printf '%s\n' "$CI_WORKFLOWS" | head -n 12 | awk '{ printf "- `%s`\n", $0 }'
fi

# ---------------------------------------------------------------------------
# 4. Candidate Entrypoints (Heuristic filename match)
# ---------------------------------------------------------------------------
echo ""
echo "## 4. Candidate Entrypoints"
ENTRIES="$(printf '%s\n' "$ALL_FILES" | grep -Ei \
  '(^|/)(main|lib|index|app|server|cli|cmd|init|entrypoint|bootstrap|program|kernel|engine)\.(go|rs|py|ts|tsx|js|mjs|cjs|java|kt|c|cc|cpp|h|hpp|rb|php|ex|exs|swift|cs)$|^cmd/[^/]+/[^/]+\.go$' \
  | { grep -Ev '(test|spec|mock|fixture|example|vendor|node_modules|documentation|docs/|generated/)' || true; } \
  | sort | head -n 30 || true)"

if [ -n "$ENTRIES" ]; then
  printf '%s\n' "$ENTRIES" | awk '{ printf "- `%s`\n", $0 }'
else
  echo "- (No obvious entrypoint filenames matched; inspect manifests above)"
fi

# ---------------------------------------------------------------------------
# 5. Largest Source Files (Top 10 by line count, excluding lock/minified/docs)
# ---------------------------------------------------------------------------
echo ""
echo "## 5. Largest Source Files (Top 10 by Lines)"
printf '%s\n' "$ALL_FILES" \
  | { grep -Eiv '\.(lock|sum|min\.js|min\.css|map|svg|png|jpg|jpeg|gif|ico|webp|mp4|mov|webm|pdf|zip|tar|gz|woff2?|ttf|eot|wasm|bin|exe|dll|so|dylib|sqlite|db|parquet|csv|tsv|json|snap|pb\.go|md|mdx|rst|adoc|org|txt)$' || true; } \
  | { grep -Eiv '(^|/)(Documentation|documentation|docs|generated|CREDITS|MAINTAINERS)(/|$)' || true; } \
  | { grep -Eiv '(package-lock\.json|pnpm-lock\.yaml|yarn\.lock|Cargo\.lock|poetry\.lock|uv\.lock)' || true; } \
  | head -n 1500 \
  | while IFS= read -r f; do
      if [ -f "$f" ]; then
        lines="$(wc -l < "$f" 2>/dev/null | tr -d ' ')"
        printf '%s\t%s\n' "${lines:-0}" "$f"
      fi
    done \
  | sort -rn \
  | head -n 10 \
  | awk -F'\t' '{ printf "- `%s` (%s lines)\n", $2, $1 }'

# ---------------------------------------------------------------------------
# 6. Git Archaeology (Genesis, Recent Pulse, Churn Hotspots, Watersheds)
# ---------------------------------------------------------------------------
echo ""
echo "## 6. Git Archaeology"
if is_git_repo && [ "${COMMIT_COUNT:-0}" -gt 0 ]; then
  echo "### 6.1 Genesis Commits (Earliest Blueprint)"
  if [ "${IS_SHALLOW:-false}" = "true" ]; then
    echo "- (Skipped: shallow clone — true genesis commits unavailable)"
  else
    GENESIS_SHAS="$(git rev-list --reverse HEAD 2>/dev/null | head -n 5 || true)"
    if [ -n "$GENESIS_SHAS" ]; then
      printf '%s\n' "$GENESIS_SHAS" | while IFS= read -r sha; do
        git show -s --format="- \`%h\` (%ad) %s" --date=short "$sha" 2>/dev/null || true
      done
    fi

    FIRST_COMMIT="$(printf '%s\n' "$GENESIS_SHAS" | head -n 1 || true)"
    if [ -n "$FIRST_COMMIT" ]; then
      echo ""
      echo "**Files in initial commit (\`${FIRST_COMMIT:0:7}\`, capped at 25):**"
      git diff-tree --root --no-renames --no-commit-id --name-only -r "$FIRST_COMMIT" 2>/dev/null \
        | head -n 25 \
        | awk '{ printf "- `%s`\n", $0 }'
    fi
  fi

  echo ""
  echo "### 6.2 Recent Pulse (Last 10 Commits)"
  git log --format="- \`%h\` (%ad) %s" --date=short -n 10 2>/dev/null || true

  echo ""
  echo "### 6.3 Churn Hotspots (Most Modified Files in Last 200 Commits)"
  git log -n 200 --no-renames --name-only --pretty=format: 2>/dev/null \
    | { grep -v '^$' || true; } \
    | { grep -Eiv '(Cargo\.lock|package-lock\.json|pnpm-lock\.yaml|yarn\.lock|poetry\.lock|uv\.lock|go\.sum)$' || true; } \
    | sort \
    | uniq -c \
    | sort -rn \
    | head -n 12 \
    | awk '{ printf "- `%s` (%s touches)\n", $2, $1 }'

  echo ""
  echo "### 6.4 Architectural Watersheds (Refactor / Rewrite / Migrate Commits)"
  WATERSHEDS="$(git log -n 300 --grep='refactor\|rewrite\|migrate\|architecture\|v2\|redesign' -i --format="- \`%h\` (%ad) %s" --date=short 2>/dev/null | head -n 8 || true)"
  if [ -n "$WATERSHEDS" ]; then
    printf '%s\n' "$WATERSHEDS"
  else
    echo "- (No explicit refactor/rewrite/architecture commits in last 300 commits)"
  fi
else
  echo "- (Skipped: git history unavailable)"
fi
