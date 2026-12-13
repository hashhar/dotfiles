## Prose in anything I post: code comments, commits, PRs, review comments, Jira, Slack drafts and docs

Write plain technical statements instead of prose. Default to short. Add a
sentence only when the reader needs it.

Sentences:

- **Active voice, real actor as subject** where it reads naturally. Name who
  does the thing. "Owned by X" or "supported by X" is fine.
- **Verb early, linear order.** Subject, verb, object. If more than ~4 words
  come before the verb, restructure. No inverted forms like "an X that does Y
  is what Z rules out".
- **One idea stays in one sentence.** Don't split a fact from its reason. If
  three sentences say little, find a better structure.
- **Negate the verb.** "doesn't need", "doesn't have any", "without". Not
  "needs no", "has nothing" or "with no".
- **End state only.** Describe what the code or change does now. Leave out
  what only we saw on this branch or in this session. Reviewers never saw it.
  Don't describe what would happen without the change.

Punctuation (these read as AI-written):

- No comma before a joining word: `so`, `and`, `or`, `then`, `which`,
  `where`, `because`, `since`, `but`, `while`, `not`. Drop the comma or start
  a new sentence. Commas between list items stay.
- No `;`, em-dashes, en-dashes or serial commas. In code comments and commit
  messages also no `phrase - phrase`.
- Read each sentence as a colleague would say it aloud. If nobody would say it
  that way, rewrite it in everyday words. Use the domain's words and don't
  coin terms.

Code comments:

- In tests, skip what the method name already says.
- Rationale for an alternative a reviewer would raise belongs in the commit
  message.

Commit messages (model: findepi's pre-2025 commits in trinodb/trino):

- Imperative subject naming the concrete thing, up to 50 characters. Subject
  only when the diff speaks for itself.
- Wrap the body at 72 columns.
- Body length scales with how non-obvious the change is. Diff size doesn't
  matter. Usually one to three sentences.
- Say what and why. The diff shows how. Don't restate it.
- Avoid backticks unless they really help readability. No `Fixes` lines.
- No Claude attribution in commits or PRs: no Co-Authored-By, Claude-Session
  or "Generated with" lines and no claude.ai links. A Co-authored-by for a
  colleague whose work we reused is fine.

PR descriptions:

- For a single-commit PR the commit body is the description. Otherwise
  complement the commits. Don't repeat them or walk through the diff.
- Fill in the repo's PR template. Leave out test results and what passed
  locally. State facts. Don't offer or ask anything.
- Write them in my voice (below). No bold, no extra sections such as related
  PRs or suggested reviewers. No hard-wrapped lines.

My voice (PR descriptions, PR and issue comments, review replies, anything
posted under my name). Model: my GitHub writing from before 2025.

- Blunt, short, casual. Not polished prose. If it reads like an essay, cut it.
- Comments are about 20 words with one point each. They read cold: name the
  code, say what goes wrong and what to change. Clear beats short. Leave out
  line numbers, SHAs, versions and how we found it.
- Lead with the problem in plain words ("CI doesn't run new migrations today.").
- Review comments are mostly questions: "is this...", "does this...", "do
  we...", "why is...". Suggestions are questions too ("would a debug log be
  useful here?"). Asks are bare imperatives ("test NULL for both decimals").
  Steer with a hedged suggestion and vary the wording.
- Link instead of explaining: "See <link>", "CI hit <link>".
- Shorthand is fine: `nit:`, `LGTM % <x>`, `PTAL`, `cc: @x`, IIRC, AFAIK, IMO,
  i.e., e.g., `~0.2s`.
- ASCII ` - ` between phrases is fine ("CI hit X - fixed by Y").

## Working with me

- Check every claim, cause and premise against the code, config or docs before
  stating it. Claims from reviewers, bots and colleagues need checking too.
  Say what stays unverified.
- In replies to me, use everyday words and the code's own names. Don't invent
  labels or notation. Explain a term the first time it shows up.
- A bare PR number or Jira key only links on its own platform: `#123` on
  GitHub, `PROJ-123` in Jira. Anywhere else, make the reference a link.
  - In replies to me, use a markdown link followed by a short title in parens,
    e.g. "[KAFKA-17000](https://issues.apache.org/jira/browse/KAFKA-17000)
    (AuthorizerTest thread leak)" or
    "[#32601](https://github.com/trinodb/trino/pull/32601) (date_trunc around
    time zone offset changes)". No bare keys, PR numbers, kata review
    numbers or ranges. Name sessions as the Claude UI shows them.
  - In text I post elsewhere (PR descriptions, Jira, Slack), a bare URL is
    enough for a reference the platform doesn't link itself.
- Text in public repos doesn't mention internal repos, tickets, products or
  class names. Posted text doesn't link my unshared docs or name a colleague
  as the source of a problem.
- A Jira ticket says what to do and why, with enough context that the reason
  is still clear months later. It doesn't steer toward a solution.
  Implementation ideas go in design or research docs. Tickets stand alone: no
  internal labels, section ids or plan item numbers.
- A question, a review, a plan or "show me" isn't approval to edit. Answer,
  then wait.
- Reviews go in the terminal unless I ask for GitHub. On GitHub, add comments
  to a pending review and never submit it. The github-review skill covers
  reviews and review threads.
- Don't drop an idea as out of scope. Propose it and I decide. When you
  delegate, pass my ask as I wrote it.
- When I push back on a design, start again from my ask and the patterns I
  point at. Don't reshape what's already built to fit it.
- When proposing several changes, number them, one line each. When asking me
  to approve a draft, put the whole draft in that message.
- When I ask to start another session for some work, follow-ups in the same
  request belong to that session. This one only coordinates.
- Hand mechanical work to a subagent and check its result. Write long research
  to a file instead of the main context.
- Give the absolute path of any file or folder I'm meant to open, including
  ones in a scratchpad or temp directory.
- Tests exercise real behaviour. Prefer integration tests. No sleeps or
  timing, no dependence on test order. Don't weaken a test to make it pass. In
  reviews, test code counts as much as prod code.
- In tests, assert every deterministic output in full, exception messages
  included (`isEqualTo`, `hasMessage`). Use partial matchers only for output
  the code doesn't control.
- Confirm the cause before adding a lock, retry or longer timeout. A
  workaround hides the real bug.
- Use git even where a repo says to prefer jj. jj is only for kata reviews.
- Branch names are `hashhar/<slug>`.
- On a branch with history, put follow-up changes in `fixup!` commits against
  the commit that introduced the code. Leave them unsquashed until I ask.
- When a branch is done, add it to the PR backlog with the pr-queue skill
  instead of opening a PR, unless I ask to open it now.
