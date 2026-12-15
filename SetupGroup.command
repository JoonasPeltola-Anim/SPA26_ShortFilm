#!/bin/bash
# ---------------------------------------------------------------------------
#  SetupGroup.command - show only YOUR group's folder in this project (Mac).
#
#  Double-click in Finder and enter your group number, or in Terminal run:
#      ./SetupGroup.command 3
#  Enter FULL (or run "./SetupGroup.command full") to show all groups again.
#
#  Other groups' folders are removed from your disk only. Their work is
#  still in git, and "git pull" keeps working as normal, but no longer
#  downloads other groups' files.
#
#  Same as SetupGroup.bat for Windows: change both if you change one.
# ---------------------------------------------------------------------------

cd "$(dirname "$0")" || exit 1
STUDENT="Content/02_StudentWork"
ROOTS=("Content/02_StudentWork" "Content/__ExternalActors__/02_StudentWork" "Content/__ExternalObjects__/02_StudentWork")

# Keep the Terminal window open when the script was double-clicked.
finish() {
    if [ -z "$ARG" ]; then
        echo
        read -r -p "Press Enter to close this window..." _
    fi
    exit "$1"
}
fail() {
    echo
    echo "Setup did not complete."
    finish 1
}

ARG="$1"

# On a new Mac, "git" asks to install Apple's developer tools first.
if ! git --version >/dev/null 2>&1; then
    echo "Git is not installed yet. If a window asks to install the"
    echo "Command Line Developer Tools, click Install and wait until it is done."
    echo "Then double-click this file again."
    fail
fi
if ! git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo "This folder is not a git clone of the project."
    fail
fi

# Git cannot cleanly remove files Unreal has open.
if pgrep -x UnrealEditor >/dev/null 2>&1; then
    echo "Unreal Editor is running. Save your work, quit Unreal, then run this again."
    fail
fi

GROUP="$ARG"
if [ -z "$GROUP" ]; then
    read -r -p "Enter your group number, or FULL to show all groups: " GROUP
fi
GROUP="$(echo "$GROUP" | tr -d '[:space:]')"
[ -z "$GROUP" ] && fail

if [ "$(echo "$GROUP" | tr '[:lower:]' '[:upper:]')" = "FULL" ]; then
    git sparse-checkout disable || fail
    echo
    echo "All group folders are visible again."
    finish 0
fi

if ! echo "$GROUP" | grep -Eq '^[0-9]+$'; then
    echo "\"$GROUP\" is not a group number."
    fail
fi

MINE="$STUDENT/Group$GROUP"
if [ -z "$(git ls-tree -d --name-only HEAD "$MINE")" ]; then
    echo "There is no folder for Group $GROUP. Available groups:"
    git ls-tree -d --name-only HEAD "$STUDENT/" | grep '/Group[0-9]' | sed 's|.*/|   |'
    fail
fi

git sparse-checkout set --no-cone --stdin <<EOF || fail
/*
!/$STUDENT/Group*/
/$MINE/
!/Content/__ExternalActors__/02_StudentWork/Group*/
/Content/__ExternalActors__/02_StudentWork/Group$GROUP/
!/Content/__ExternalObjects__/02_StudentWork/Group*/
/Content/__ExternalObjects__/02_StudentWork/Group$GROUP/
EOF

# From now on, "git pull" downloads only the files this computer shows.
# Other groups' files are fetched only if they are needed (e.g. after FULL).
if git remote get-url origin >/dev/null 2>&1; then
    git config remote.origin.promisor true
    git config remote.origin.partialclonefilter blob:none
fi
# After a pull, git normally prints how many lines changed in each file.
# To count them it must download every changed file, other groups' too.
git config merge.stat false

# Folders from other groups that are still on disk.
leftovers() {
    for root in "${ROOTS[@]}"; do
        for d in "$root"/Group*/; do
            [ -d "$d" ] || continue
            d="${d%/}"
            [ "$(basename "$d")" = "Group$GROUP" ] || echo "$d"
        done
    done
}

# Git reports success even when it had to leave folders behind (files you
# changed or added there, or files another program has open). Check.
LEFT="$(leftovers)"
if [ -n "$LEFT" ]; then
    echo
    echo "These folders from other groups are still on your disk:"
    echo "$LEFT" | sed 's/^/   /'
    echo
    echo "Files in them you have changed or added (empty list = none):"
    git status --short -- "${ROOTS[@]}" | grep -v "/Group$GROUP/"
    echo
    echo "If any of those files is YOUR work, answer N, move it into your own"
    echo "group folder, and run this again. Everything else is safe in git."
    read -r -p "Delete the other groups' folders from this computer? (Y/N): " ANSWER
    if [ "$(echo "$ANSWER" | tr '[:lower:]' '[:upper:]')" != "Y" ]; then
        echo "Nothing was deleted."
        fail
    fi
    echo "$LEFT" | while IFS= read -r d; do rm -rf "$d"; done
    git sparse-checkout reapply
    STILL="$(leftovers)"
    if [ -n "$STILL" ]; then
        echo "$STILL" | sed 's/^/Could not delete /'
        echo "Another program has files open there. Quit Unreal, Dropbox and"
        echo "Finder windows in this folder, or restart the Mac, then run this again."
        fail
    fi
fi

echo
echo "You're set up as Group $GROUP."
echo "Only commit work inside $MINE"
echo "(Run this again with FULL to see every group's folder.)"
finish 0
