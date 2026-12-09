#!/bin/sh
# release_tags.sh VERSION < existing-tags
#
# Prints the Docker tags a release of VERSION (W.X.Y.Z: the cppagent version W.X.Y plus
# HEMSaw's build number Z) gets, one per line: always W.X.Y.Z, then W.X and latest each
# only when VERSION is the highest release (no "-" pre-release suffix) in that minor or
# overall. The existing git tags come on stdin (git tag -l); tags that are not W.X.Y.Z
# releases are ignored. So a hotfix to an older minor (2.7.0.14 after 2.8.0.6) moves only
# 2.7, never latest, and a pre-release (2.9.0.0-rc.1) gets only its own tag.
# There is no major (W) tag: W.X follows upstream cppagent, whose minor releases can need
# agent.cfg changes, so saws pin W.X and move to a new minor with ssUpgrade.
set -eu

v=${1:?usage: release_tags.sh W.X.Y.Z < tags}
if ! echo "$v" | grep -Eq '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+(-[0-9A-Za-z.-]+)?$'; then
	echo "release_tags.sh: $v is not W.X.Y.Z" >&2
	exit 1
fi
echo "$v"
case "$v" in *-*) exit 0 ;; esac
minor=$(echo "$v" | cut -d. -f1-2)

# releases already tagged, plus this one (its tag may not be in the list yet)
releases=$( (grep -E '^[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+$' || true; echo "$v") | sort -u -V)

highest() { # highest release starting with $1 ("" for all)
	echo "$releases" | grep -E "^${1}" | tail -n 1
}

[ "$(highest "$(echo "$minor" | sed 's/\./\\./g')\.")" = "$v" ] && echo "$minor"
[ "$(highest "")" = "$v" ] && echo latest
exit 0
