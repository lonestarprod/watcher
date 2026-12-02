# Sourced by bin/spawn.sh and bin/hygiene-run.sh (card #310): act as the project's own
# author App. `watcher_app_env <repo> <bin dir> [--identity]` — when
# /etc/watcher/apps/<repo name>/ exists (deploy/app-setup.py keys it on the repo's name), it
# exports WATCHER_APP_PROJECT and GH_APP_DIR so the `gh` shim mints that App's token, and
# the two GIT_CONFIG_* pairs that empty `credential.helper` and then set it to
# bin/shim/gh-credential, so a git fetch or push over https is logged in the same way. The
# empty one first resets the list, so a leftover `gh auth setup-git` helper for a retired
# account is never asked. --identity also exports the App's bot name and email as the
# commit author. With no such folder nothing is exported and the box is exactly as it was.
watcher_app_env() {
  local repo="$1" bindir="$2" ident="${3:-}" apps="${WATCHER_APPS_DIR:-/etc/watcher/apps}"
  local name="${repo##*/}" app_id app_mail
  [ -n "$repo" ] && [ -d "$apps/$name" ] || return 0
  export WATCHER_APP_PROJECT="$name" GH_APP_DIR="$apps/$name"
  if [ "$ident" = --identity ] \
     && app_id="$("$bindir/gh-app-token.sh" "$WATCHER_APP_PROJECT" author --identity 2>/dev/null)" && [ -n "$app_id" ]; then
    export GIT_AUTHOR_NAME="${app_id%% <*}" GIT_COMMITTER_NAME="${app_id%% <*}"
    app_mail="${app_id#*<}"; export GIT_AUTHOR_EMAIL="${app_mail%>}" GIT_COMMITTER_EMAIL="${app_mail%>}"
  fi
  export GIT_CONFIG_COUNT=2 GIT_CONFIG_KEY_0=credential.helper GIT_CONFIG_VALUE_0= \
         GIT_CONFIG_KEY_1=credential.helper GIT_CONFIG_VALUE_1="!$bindir/shim/gh-credential"
}
