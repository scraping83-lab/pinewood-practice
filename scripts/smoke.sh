#!/usr/bin/env bash
base=http://localhost:8080
fail=0

ok() { echo "PASS $1"; echo "- PASS $1" >> "${GITHUB_STEP_SUMMARY:-/dev/null}"; }
bad() { echo "FAIL $1"; echo "- FAIL $1" >> "${GITHUB_STEP_SUMMARY:-/dev/null}"; fail=1; }

headers=$(curl -sI "$base/")
echo "$headers" | grep -qi "^x-content-type-options: nosniff" && ok "nosniff header" || bad "nosniff header"
echo "$headers" | grep -qi "^x-frame-options: deny" && ok "frame header" || bad "frame header"
echo "$headers" | grep -qi "^server: nginx/" && bad "server version hidden" || ok "server version hidden"

code=$(curl -s -o /dev/null -w "%{http_code}" "$base/nope")
page=$(curl -s "$base/nope")
[ "$code" = "404" ] && echo "$page" | grep -q "Page not found" && ok "custom 404 page" || bad "custom 404 page"

code=$(curl -s -o /dev/null -w "%{http_code}" "$base/old-menu")
place=$(curl -sI "$base/old-menu" | grep -i "^location:")
[ "$code" = "301" ] && echo "$place" | grep -q "/menu.html" && ok "old menu redirect" || bad "old menu redirect"

curl -sI -H "Accept-Encoding: gzip" "$base/style.css" | grep -qi "^content-encoding: gzip" && ok "css is gzipped" || bad "css is gzipped"

curl -sI "$base/img/logo.png" | grep -qi "^cache-control: max-age=2592000" && ok "images cached for 30 days" || bad "images cached for 30 days"

size=$(docker image inspect bakery --format '{{.Size}}')
[ "$size" -lt 100000000 ] && ok "image under 100 MB" || bad "image under 100 MB"

for i in $(seq 1 15); do
  state=$(docker inspect --format '{{.State.Health.Status}}' bakery 2>/dev/null)
  [ "$state" = "healthy" ] && break
  sleep 1
done
[ "$state" = "healthy" ] && ok "container is healthy" || bad "container is healthy"

exit $fail
