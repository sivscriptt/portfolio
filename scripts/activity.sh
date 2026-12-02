#!/usr/bin/env bash
# Writes activity.json: the GitHub contribution calendar for the last year.
set -euo pipefail
USER_LOGIN="${USER_LOGIN:-sivscriptt}"
gh api graphql -f login="$USER_LOGIN" -f query='
query($login: String!) {
  user(login: $login) {
    contributionsCollection {
      contributionCalendar {
        totalContributions
        weeks { contributionDays { date contributionCount contributionLevel } }
      }
    }
  }
}' | jq -c --arg updated "$(date -u +%Y-%m-%dT%H:%MZ)" '
  .data.user.contributionsCollection.contributionCalendar
  | { updated: $updated,
      total: .totalContributions,
      days: [ .weeks[].contributionDays[]
              | [ .date, .contributionCount,
                  ({"NONE":0,"FIRST_QUARTILE":1,"SECOND_QUARTILE":2,"THIRD_QUARTILE":3,"FOURTH_QUARTILE":4}[.contributionLevel]) ] ] }' > activity.json
