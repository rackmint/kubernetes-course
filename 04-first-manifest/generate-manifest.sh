#!/usr/bin/env bash
# Don't write manifests from scratch: have kubectl generate a valid starting point.
set -euo pipefail
echo "== kubectl run ... --dry-run=client -o yaml   (builds the object locally, creates nothing)"
kubectl run web --image=nginx:1.25 --port=80 --dry-run=client -o yaml
echo; echo "== the right apiVersion for a kind"
kubectl api-resources | grep -iE '^(NAME|pods |deployments|ingresses)' || true
echo; echo "== and the field reference"
kubectl explain deployment | head -8
