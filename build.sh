#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")"

echo "[= Docker TSX/TS build script =]"
echo

echo "[1/4] Building Docker image..."
docker build -t tsx-build-env .

echo
echo "[2/4] Running container and compiling..."
docker rm -f tsx-container >/dev/null 2>&1 || true
docker run --name tsx-container tsx-build-env sh -c "npm install && npm run build"

echo
echo "[3/4] Copying build output from container to local..."
docker cp "tsx-container:/app/dist/." .

echo
echo "[4/4] Removing container..."
if ! docker rm tsx-container; then
  echo "WARNING: Failed to remove container (may already be removed)."
fi

echo
echo "[= Build completed successfully. Output copied into: $(pwd) =]"

echo "===== Git commit ====="
read -r -p "Enter a commit message: " commitMsg
if [[ -z "${commitMsg}" ]]; then
  echo "ERROR: commit message is empty."
  exit 1
fi

git add .
git commit -m "${commitMsg}"
git push

echo "================================"
echo "Commit succeeded. Message: ${commitMsg}"
echo "================================"


