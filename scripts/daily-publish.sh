#!/bin/sh
# Daily wiki refresh: scrape OSRS + RS3 into the persistent SQLite DBs, then
# commit the extracted JSON under data/ to the repo and push it.
#
# Runs inside the Dockerfile.cron image, triggered by any external scheduler.
#
# Only output that passed its checks is published:
#   - a game whose pipeline exits non-zero (failed step, crash, timeout) has
#     its output restored to HEAD; the other game is still published,
#   - scripts/check-data.mjs then gates everything (valid JSON, key files not
#     shrinking > 5%) and writes data/manifest.json; if it fails nothing is
#     committed.
#
# Exit status: 0 = published (or nothing changed, or another healthy run holds
# the lock); 1 = a game failed, the gate failed, the push failed, or the lock
# has been held for more than LOCK_STALE_HOURS.
#
# Env:
#   STATE_DIR           persistent volume (default /state):
#                         db/database.sqlite, db/database-rs3.sqlite,
#                         repo/ (git checkout that gets committed),
#                         wiki-data-rs3/, ssh/
#   GIT_DEPLOY_KEY_B64  base64 of a write deploy key for GIT_REMOTE (or put the
#                       key at $STATE_DIR/ssh/deploy_key)
#   GIT_REMOTE          default git@github.com:Flipping-Utilities/parsed-osrs.git
#   GIT_BRANCH          default main
#   GIT_KNOWN_HOSTS     pinned SSH host keys (default /etc/ssh/github_known_hosts,
#                       baked into the image)
#   GAMES               default "osrs rs3"
#   GAME_TIMEOUT        per-game limit for the pipeline, `timeout` syntax
#                       (default 4h; raise it for a cold dump)
#   LOCK_STALE_HOURS    a lock held longer than this fails the run (default 6)
#   DISCORD_USERNAME    optional contact for the wiki User-Agent (the default
#                       contact is the maintainer)
#   SCRAPER_GIT_SHA     scraper commit, recorded in data/manifest.json
set -eu

STATE_DIR=${STATE_DIR:-/state}
GIT_REMOTE=${GIT_REMOTE:-git@github.com:Flipping-Utilities/parsed-osrs.git}
GIT_BRANCH=${GIT_BRANCH:-main}
GIT_KNOWN_HOSTS=${GIT_KNOWN_HOSTS:-/etc/ssh/github_known_hosts}
GAMES=${GAMES:-osrs rs3}
GAME_TIMEOUT=${GAME_TIMEOUT:-4h}
LOCK_STALE_HOURS=${LOCK_STALE_HOURS:-6}
REPO="$STATE_DIR/repo"
APP_DIR=${APP_DIR:-/app}

log() { echo "[daily-publish] $(date -u +%FT%TZ) $*"; }

mkdir -p "$STATE_DIR/db" "$STATE_DIR/ssh" "$STATE_DIR/wiki-data-rs3"

# Never run two refreshes at once (a slow run + the next day's tick). The
# holder records its start time so a hung run is reported instead of
# silently blocking every later tick.
LOCK_STARTED="$STATE_DIR/.lock.started"
exec 9>"$STATE_DIR/.lock"
if ! flock -n 9; then
  started=$(cat "$LOCK_STARTED" 2>/dev/null || echo "")
  case "$started" in
    '' | *[!0-9]*)
      log "another run holds the lock (start time unknown), exiting"
      exit 0
      ;;
  esac
  age=$(($(date +%s) - started))
  if [ "$age" -gt $((LOCK_STALE_HOURS * 3600)) ]; then
    log "ERROR: another run has held the lock for ${age}s (> ${LOCK_STALE_HOURS}h): it is probably stuck"
    exit 1
  fi
  log "another run holds the lock (started ${age}s ago), exiting"
  exit 0
fi
date +%s >"$LOCK_STARTED"
trap 'rm -f "$LOCK_STARTED"' EXIT

# --- git auth ---------------------------------------------------------------
# Either GIT_DEPLOY_KEY_B64 or a key file already placed on the volume.
KEY="$STATE_DIR/ssh/deploy_key"
if [ -n "${GIT_DEPLOY_KEY_B64:-}" ]; then
  printf '%s' "$GIT_DEPLOY_KEY_B64" | base64 -d >"$KEY"
fi
[ -s "$KEY" ] || { log "no deploy key: set GIT_DEPLOY_KEY_B64 or create $KEY"; exit 1; }
chmod 600 "$KEY"
export GIT_SSH_COMMAND="ssh -i $KEY -o IdentitiesOnly=yes -o StrictHostKeyChecking=yes -o UserKnownHostsFile=$GIT_KNOWN_HOSTS"
export GIT_AUTHOR_NAME="${GIT_AUTHOR_NAME:-wiki-scraper}"
export GIT_AUTHOR_EMAIL="${GIT_AUTHOR_EMAIL:-wiki-scraper@users.noreply.github.com}"
export GIT_COMMITTER_NAME="$GIT_AUTHOR_NAME"
export GIT_COMMITTER_EMAIL="$GIT_AUTHOR_EMAIL"

# --- sync checkout ----------------------------------------------------------
if [ ! -d "$REPO/.git" ]; then
  log "cloning $GIT_REMOTE"
  git clone --depth=1 --branch "$GIT_BRANCH" "$GIT_REMOTE" "$REPO"
fi
cd "$REPO"
# A previous run may have died mid-rebase; clear it before resetting.
git rebase --abort 2>/dev/null || true
git fetch --depth=1 origin "$GIT_BRANCH"
git reset --hard FETCH_HEAD
git clean -fdq data

# Shallow fetches leave yesterday's commits reachable only from the reflog;
# prune them weekly so the checkout does not grow forever.
if [ "$(date -u +%u)" = "1" ]; then
  log "weekly git gc"
  { git reflog expire --expire=now --all && git gc --prune=now -q; } || log "WARN: git gc failed"
fi

# Restore a game's output to HEAD (tracked files back, new files removed).
# osrs owns data/ except data/rs3; rs3 owns data/rs3.
restore_game() {
  case "$1" in
    osrs) set -- data ':(exclude)data/rs3' ;;
    rs3) set -- data/rs3 ;;
    all) set -- data ;;
    *) log "WARN: unknown game $1, restoring all data"; set -- data ;;
  esac
  # checkout errors when the pathspec matches nothing in HEAD (new game).
  if git cat-file -e "HEAD:$1" 2>/dev/null; then
    git checkout -q HEAD -- "$@"
  fi
  git clean -fdq -- "$@"
}

# --- scrape -----------------------------------------------------------------
# Aliases change slowly; the image skips the redirect sweep (a few minutes per
# game) except on Mondays.
if [ "$(date -u +%u)" = "1" ]; then
  export SKIP_REDIRECT_REFRESH=false
fi
# Run from APP_DIR so relative fallbacks (./output, ...) stay out of the repo.
cd "$APP_DIR"
# Both pipelines create the OSRS and RS3 output folders at import time, so
# every path is set for every run.
export DATA_FOLDER_PATH="$REPO/data" WIKI_FOLDER_PATH="$REPO/data"
export DATA_FOLDER_PATH_RS3="$REPO/data/rs3" WIKI_FOLDER_PATH_RS3="$STATE_DIR/wiki-data-rs3"
export DB_PATH="$STATE_DIR/db/database.sqlite" DB_PATH_RS3="$STATE_DIR/db/database-rs3.sqlite"
failed=""
for game in $GAMES; do
  log "scraping $game (timeout $GAME_TIMEOUT)"
  rc=0
  # Exit codes: 0 ok, 2 a step failed, 1 crash, 124/137 timeout.
  GAME=$game timeout -k 5m "$GAME_TIMEOUT" node dist/src/main.js || rc=$?
  if [ "$rc" -ne 0 ]; then
    log "ERROR: $game pipeline exited $rc, keeping its published output"
    failed="$failed $game"
  fi
done

# --- gate -------------------------------------------------------------------
cd "$REPO"
for game in $failed; do
  restore_game "$game"
done

if [ -z "$(git status --porcelain -- data ':(exclude)data/manifest.json')" ]; then
  log "no data changes"
else
  if ! GAMES="$GAMES" FAILED_GAMES="$failed" node "$APP_DIR/scripts/check-data.mjs"; then
    log "ERROR: data check failed, discarding all output"
    restore_game all
    exit 1
  fi

  # --- publish --------------------------------------------------------------
  git add -A data
  msg="update - $(date -u +%Y/%m/%d)"
  [ -n "$failed" ] && msg="$msg (failed:$failed)"
  git commit -q -m "$msg"
  # Someone may have pushed code meanwhile; data/ is only written here.
  # Replay just our commit on top of the remote tip (a plain `pull --rebase`
  # on a depth-1 clone replays the shallow root and conflicts).
  pushed=""
  for attempt in 1 2 3; do
    git fetch -q --depth=1 origin "$GIT_BRANCH"
    if ! git rebase -q --onto FETCH_HEAD HEAD~1; then
      git rebase --abort 2>/dev/null || true
      log "ERROR: rebase onto origin/$GIT_BRANCH failed (conflicting push?), not publishing"
      exit 1
    fi
    if git push -q origin "HEAD:$GIT_BRANCH"; then
      pushed=1
      break
    fi
    log "push rejected (attempt $attempt), retrying"
  done
  [ -n "$pushed" ] || { log "ERROR: push failed after 3 attempts"; exit 1; }

  git fetch -q --depth=1 origin "$GIT_BRANCH"
  if [ "$(git rev-parse HEAD)" != "$(git rev-parse FETCH_HEAD)" ]; then
    log "ERROR: origin/$GIT_BRANCH is $(git rev-parse --short FETCH_HEAD), expected $(git rev-parse --short HEAD)"
    exit 1
  fi
  log "pushed $(git rev-parse --short HEAD): $(git show --stat --format= HEAD | tail -1)"
fi

if [ -n "$failed" ]; then
  log "scrape failed for:$failed"
  exit 1
fi
log "done"
