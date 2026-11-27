#!/usr/bin/env bash
# Feed each broken manifest to the API server (server-side dry run: nothing is created) and read the errors.
set -uo pipefail
cd "$(dirname "$0")"
for f in broken/bad-indent.yaml broken/wrong-api-version.yaml broken/wrong-kind-case.yaml broken/image-typo.yaml; do
  printf '\n\033[1m== %s\033[0m\n' "$f"
  kubectl apply --dry-run=server -f "$f" 2>&1 | head -5
done
echo
echo "image-typo.yaml passes validation (it's well-formed) but fails at RUNTIME: kubectl apply -f broken/image-typo.yaml; kubectl get pod image-typo (ErrImagePull)."
echo "Clean up: kubectl delete pod image-typo"
