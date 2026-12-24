#!/usr/bin/env bash
# Push Poixe AI Blog main using the poixeai PAT (gh default credential is terobox -> 403).
# Uses the local proxy when it is up and falls back to a direct connection otherwise.
set -euo pipefail
cd /home/leon/projects/poixeai-blog
TOKEN=$(cat /home/leon/projects/poixe-growth/.gh_token_poixeai)
AUTH=$(printf "x-access-token:%s" "$TOKEN" | base64 -w0)
PUSH_URL="https://github.com/poixeai/blog.git"
for PORT in 12555 12333; do
    if timeout 3 bash -c "exec 3<>/dev/tcp/127.0.0.1/$PORT" 2>/dev/null; then
        if git -c http.https://github.com.proxy=http://127.0.0.1:$PORT \
            -c http.extraHeader="Authorization: Basic $AUTH" \
            push "$PUSH_URL" HEAD:refs/heads/main; then
            echo "pushed via proxy 127.0.0.1:$PORT"
            echo "ahead=$(git log --oneline origin/main..main | wc -l)"
            exit 0
        fi
        echo "push via proxy 127.0.0.1:$PORT failed, trying next" >&2
    fi
done
echo "trying direct push" >&2
git -c http.https://github.com.proxy= \
    -c http.extraHeader="Authorization: Basic $AUTH" \
    push "$PUSH_URL" HEAD:refs/heads/main
echo "pushed direct"
echo "ahead=$(git log --oneline origin/main..main | wc -l)"
