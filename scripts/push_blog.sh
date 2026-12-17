#!/usr/bin/env bash
# Push Poixe AI Blog main using the poixeai PAT (gh default credential is terobox -> 403).
set -euo pipefail
cd /home/leon/projects/poixeai-blog
TOKEN=$(cat /home/leon/projects/poixe-growth/.gh_token_poixeai)
AUTH=$(printf "x-access-token:%s" "$TOKEN" | base64 -w0)
git -c http.https://github.com.proxy=http://127.0.0.1:14125 \
    -c http.extraHeader="Authorization: Basic $AUTH" \
    push origin main
echo "ahead=$(git log --oneline origin/main..main | wc -l)"
