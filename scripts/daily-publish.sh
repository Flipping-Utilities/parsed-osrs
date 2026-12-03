#!/bin/sh
# Daily wiki refresh: scrape OSRS + RS3 into the persistent SQLite DBs, then
# commit the extracted JSON under data/ to the repo and push it.
#
# Runs inside the `runner` image (see Dockerfile) as a Coolify scheduled task.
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
#   GAMES               default "osrs rs3"
#   DISCORD_USERNAME    identifies us in the wiki User-Agent
set -eu

STATE_DIR=${STATE_DIR:-/state}
GIT_REMOTE=${GIT_REMOTE:-git@github.com:Flipping-Utilities/parsed-osrs.git}
GIT_BRANCH=${GIT_BRANCH:-main}
GAMES=${GAMES:-osrs rs3}
REPO="$STATE_DIR/repo"
APP_DIR=${APP_DIR:-/app}

log() { echo "[daily-publish] $(date -u +%FT%TZ) $*"; }

mkdir -p "$STATE_DIR/db" "$STATE_DIR/ssh" "$STATE_DIR/wiki-data-rs3"

# Never run two refreshes at once (a slow run + the next day's tick).
exec 9>"$STATE_DIR/.lock"
if ! flock -n 9; then
  log "another run holds the lock, exiting"
  exit 0
fi

# --- git auth ---------------------------------------------------------------
# Either GIT_DEPLOY_KEY_B64 or a key file already placed on the volume.
KEY="$STATE_DIR/ssh/deploy_key"
if [ -n "${GIT_DEPLOY_KEY_B64:-}" ]; then
  printf '%s' "$GIT_DEPLOY_KEY_B64" | base64 -d >"$KEY"
fi
[ -s "$KEY" ] || { log "no deploy key: set GIT_DEPLOY_KEY_B64 or create $KEY"; exit 1; }
chmod 600 "$KEY"
export GIT_SSH_COMMAND="ssh -i $KEY -o IdentitiesOnly=yes -o StrictHostKeyChecking=accept-new -o UserKnownHostsFile=$STATE_DIR/ssh/known_hosts"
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
git fetch --depth=1 origin "$GIT_BRANCH"
git reset --hard "origin/$GIT_BRANCH"
git clean -fdq data

# --- scrape -----------------------------------------------------------------
# Aliases change slowly; the image skips the ~30 min redirect sweep except on
# Mondays.
if [ "$(date -u +%u)" = "1" ]; then
  export SKIP_REDIRECT_REFRESH=false
fi
# Run from APP_DIR so relative fallbacks (./output, ...) stay out of the repo.
cd "$APP_DIR"
failed=""
for game in $GAMES; do
  log "scraping $game"
  if [ "$game" = "rs3" ]; then
    env GAME=rs3 \
      DATA_FOLDER_PATH="$REPO/data" WIKI_FOLDER_PATH="$REPO/data" \
      DATA_FOLDER_PATH_RS3="$REPO/data/rs3" WIKI_FOLDER_PATH_RS3="$STATE_DIR/wiki-data-rs3" \
      DB_PATH_RS3="$STATE_DIR/db/database-rs3.sqlite" \
      node dist/src/main.js || failed="$failed $game"
  else
    env GAME=osrs \
      DATA_FOLDER_PATH="$REPO/data" WIKI_FOLDER_PATH="$REPO/data" \
      DB_PATH="$STATE_DIR/db/database.sqlite" \
      node dist/src/main.js || failed="$failed $game"
  fi
done

# --- publish ----------------------------------------------------------------
cd "$REPO"
git add -A data
if git diff --cached --quiet; then
  log "no data changes"
else
  msg="update - $(date -u +%Y/%m/%d)"
  [ -n "$failed" ] && msg="$msg (failed:$failed)"
  git commit -q -m "$msg"
  # Someone may have pushed code meanwhile; data/ is only written here.
  git pull -q --rebase --depth=1 origin "$GIT_BRANCH" || true
  git push origin "HEAD:$GIT_BRANCH"
  log "pushed $(git rev-parse --short HEAD): $(git show --stat --format= HEAD | tail -1)"
fi

if [ -n "$failed" ]; then
  log "scrape failed for:$failed"
  exit 1
fi
log "done"
