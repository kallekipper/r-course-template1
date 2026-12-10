#!/usr/bin/env bash
# Pass the codespace's GitHub credentials to RStudio, so that pushing from
# RStudio's Git pane works. RStudio Server starts R sessions with a cleaned-up
# environment, but R reads ~/.Renviron at startup and the Git pane and terminal
# inherit the session's environment. The codespace's credential helper
# (/.codespaces/bin/gitcredential_github.sh) needs both variables below.
# Runs on every attach, because the token may change between starts.
set -eu
umask 077

renviron="$HOME/.Renviron"

# Diagnostic: record when this runs and which variable names it sees (no values)
echo "$(date -Is) run; vars: $(env | grep -E '^(GITHUB|CODESPACE)' | cut -d= -f1 | tr '\n' ' ')" >> "$HOME/rstudio-git.log"

if [ -z "${GITHUB_TOKEN:-}" ] || [ -z "${GITHUB_SERVER_URL:-}" ]; then
  echo "rstudio-git: GITHUB_TOKEN or GITHUB_SERVER_URL not set; $renviron unchanged" >&2
  exit 0
fi

touch "$renviron"
# Replace old values, keep any other lines
grep -v -E '^(GITHUB_TOKEN|GITHUB_SERVER_URL)=' "$renviron" > "$renviron.tmp" || true
printf 'GITHUB_TOKEN=%s\nGITHUB_SERVER_URL=%s\n' "$GITHUB_TOKEN" "$GITHUB_SERVER_URL" >> "$renviron.tmp"
mv "$renviron.tmp" "$renviron"
chmod 600 "$renviron"

echo "rstudio-git: GitHub credentials passed to RStudio (restart the R session to pick them up)"
