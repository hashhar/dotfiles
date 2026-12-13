---
name: kata
description: >
  Puts a local branch up for my review in kata and works through the comments I
  leave there. Use when asked to create, open, refresh, archive or delete a kata
  review, to read or reply to comments in kata, for a localhost:7878 or
  localhost:7879 link, or when the kata MCP tools are missing from the session.
---

# kata

I review local branches in kata before anything goes to GitHub. kata's own
guide covers the tools, so read the MCP resource `skill://kata/review` first.
This skill covers my setup and how I work.

## Servers

Both run in Docker and share the same reviews:

- 7878: the `kata` MCP server that Claude uses.
- 7879: my own build. Give me links on this port:
  `http://localhost:7879/r/<repo>/<review number>`.

They don't restart on their own. Start them with
`docker start kata-kata-1 kata-daily-kata-1`.

The MCP tools are missing when 7878 was down at session start. Start it and ask
me to reconnect `kata` in `/mcp`. If that doesn't work, call the MCP endpoint
from `~/.claude.json` with curl: `initialize`, `notifications/initialized` and
then `tools/call`, with the `Mcp-Session-Id` header from the first response.

## Let kata see git changes

kata reads jj, and jj doesn't see a git commit, amend, rebase or new branch
until it imports it. After every such change:

1. Run `jj git import` in the repo's main checkout. Worktrees share its refs.
2. Call `refresh_review`.

If jj's `@-` in the main checkout doesn't match git's `HEAD`, run `jj st` there
before any `jj --ignore-working-copy` command. Otherwise jj can overwrite git's
index with the old tree.

## Create a review

- Check `list_reviews` first. A branch that has a review gets a refresh, never
  a second review.
- One review covers the whole branch. The revset is `trunk()..<branch>`. For a
  stacked branch it is `<parent branch>..<branch>`.
- The name is the branch slug. The summary is the proposed PR description, or
  the PR link and title when there is a PR.
- For someone else's PR, fetch it as a local branch `tmp/review/pr-<number>` first.
- Check that the review shows every commit of the branch, then give me the link.

## Work through my comments

- Reply in kata. Don't change code until I say so. Obvious fixes are fine when
  I ask for them.
- Replies stay drafts until `publish_session`, so publish at the end.
- After a change, refresh the review and tell me which two patchsets to compare.
- Resolve a comment only when the refreshed patchset has its fix. Leave my
  questions open for me to resolve.
- Act as Claude. Don't act as me unless I ask.

## Finish

When the branch is merged or dropped, archive its review. Delete one only when
I ask.
