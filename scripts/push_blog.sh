#!/usr/bin/env bash
# Push Poixe AI Blog main using the poixeai PAT (gh default credential is terobox -> 403).
# Uses the local proxy when it is up and falls back to a direct connection otherwise.
set -euo pipefail
cd /home/leon/projects/poixeai-blog
TOKEN=$(cat /home/leon/projects/poixe-growth/.gh_token_poixeai)
AUTH=$(printf "x-access-token:%s" "$TOKEN" | base64 -w0)
if timeout 3 bash -c 'exec 3<>/dev/tcp/127.0.0.1/14125' 2>/dev/null; then
    git -c http.https://github.com.proxy=http://127.0.0.1:14125 \
        -c http.extraHeader="Authorization: Basic $AUTH" \
        push origin main
else
    echo "proxy 127.0.0.1:14125 unreachable, pushing direct" >&2
    git -c http.https://github.com.proxy= \
        -c http.extraHeader="Authorization: Basic $AUTH" \
        push origin main
fi
echo "ahead=$(git log --oneline origin/main..main | wc -l)"
