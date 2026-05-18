#!/bin/bash
set -euo pipefail

# Based on the deploy_loop.sh attachment from CUSTESC-60137.
if [ -z "${1:-}" ]; then
  echo "Error: provide the number of repetitions."
  echo "Example: ./deploy_loop.sh 160"
  exit 1
fi

LOOPS="$1"
BASE_BRANCH="${BASE_BRANCH:-main}"
DEPLOY_DIR="${DEPLOY_DIR:-dist}"
BRANCH_PREFIX="${BRANCH_PREFIX:-feature/auto-test}"
SKIP_DEPLOY="${SKIP_DEPLOY:-0}"

echo "Starting $LOOPS branch iterations from $BASE_BRANCH."

for (( i=1; i<=LOOPS; i++ ))
do
  BRANCH_NAME=$(printf "%s-%03d" "$BRANCH_PREFIX" "$i")
  FILE_NAME=$(printf "branch-markers/auto-test-%03d.txt" "$i")

  echo "----------------------------------------"
  echo "Iteration $i of $LOOPS"
  echo "Creating branch: $BRANCH_NAME"

  git checkout "$BASE_BRANCH"
  git pull origin "$BASE_BRANCH"
  git checkout -B "$BRANCH_NAME"

  mkdir -p branch-markers
  printf "branch=%s\niteration=%s\n" "$BRANCH_NAME" "$i" > "$FILE_NAME"

  git add "$FILE_NAME"
  git commit -m "auto: add branch marker $i"
  git push -u origin "$BRANCH_NAME" --force-with-lease

  if [ "$SKIP_DEPLOY" = "1" ]; then
    echo "Skipping Cloudflare Pages deploy because SKIP_DEPLOY=1."
  else
    echo "Deploying to Cloudflare Pages..."
    npx wrangler pages deploy "$DEPLOY_DIR" --branch "$BRANCH_NAME"
  fi

  echo "Iteration $i complete."
done

echo "Creating target repro branch: dev5"
git checkout "$BASE_BRANCH"
git pull origin "$BASE_BRANCH"
git checkout -B dev5
mkdir -p branch-markers
printf "branch=dev5\nexpected_page=2\n" > branch-markers/dev5.txt
git add branch-markers/dev5.txt
git commit -m "auto: add dev5 branch marker"
git push -u origin dev5 --force-with-lease

if [ "$SKIP_DEPLOY" != "1" ]; then
  npx wrangler pages deploy "$DEPLOY_DIR" --branch dev5
fi

git checkout "$BASE_BRANCH"
echo "Finished."
