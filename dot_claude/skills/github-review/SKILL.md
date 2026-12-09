---
name: github-review
description: >
  Reviews a GitHub pull request or handles review threads on one: drafting
  review comments, posting them as a pending review, checking whether earlier
  comments were addressed, and replying to or resolving threads on my own PRs.
  Use when asked to review a PR, leave or draft review comments, address or
  resolve review comments, check that feedback was fixed, or reply to
  reviewers. Read with the pr-comments skill, which fetches the threads.
---

# GitHub review

Reviews go out under my name. Write comments in my voice from CLAUDE.md.

## Before reviewing

- Fetch every thread with the pr-comments skill, resolved, outdated and bot
  ones too. Don't repeat a point already raised. Reply in its thread instead.
- Ask whether the change could be simpler, whether it's worth its complexity
  and whether its premise holds.
- Check bot claims in the code before applying or repeating them. Bots like
  CodeRabbit ask for guards against states the code already rules out. Name
  the invariant that covers such a guard and propose cutting it.
- Skip rebase and conflict trivia.

## Checking earlier feedback

- A comment counts as addressed only when the code at the PR head shows it.
  A reply or a resolved thread doesn't count.

## Drafting comments

- Each comment names the code, says what goes wrong and suggests what to do
  instead. Keep only comments that matter. Mark optional asks as optional
  ("fine to ignore, we can follow up").
- Flag added code comments that are too long and suggest a shorter one.
- Rate test-code defects like prod-code defects.
- The review body opens with "lgtm" or "lgtm % comments". A design-critical
  review ends with concrete options, cheapest first, each one or two lines
  naming the code to change.
- Give a one-line verdict on every PR in scope, even with no comments.

## Posting

- Reviews go in the terminal unless I ask for GitHub.
- On GitHub, add comments to a PENDING review and never submit it. GitHub
  allows one pending review per PR per user, so add to an existing one. Create
  it with GraphQL addPullRequestReview without an event, then
  addPullRequestReviewThread or addPullRequestReviewThreadReply. Confirm the
  state is PENDING and report the review id.
- Comments I left on PR commits don't show in the PR review. Move them into
  the pending review on the matching line at the PR head, check the anchor
  against the stored diffHunk, then delete the commit comments.
- I edit pending comments on GitHub and GitHub keeps no history for them.
  Keep the text you last wrote in the scratchpad. Before changing a pending
  comment, fetch it and leave it alone if it differs.
- Don't mark a PR ready, request reviewers, post bot commands or close PRs
  until I say so.
- When I say to post a batch of comments or replies live, wait a random 30 to
  120 seconds between posts. Read the threads back when done.

## Threads on my own PRs

- Thumbs-up and resolve a thread whose fix we applied.
- Reply only where we disagree or need to explain. Don't reply to bots unless
  we decline their point.

## Delegating

A forked or delegated reviewer may not load this skill. Put the rules above
in its brief.
