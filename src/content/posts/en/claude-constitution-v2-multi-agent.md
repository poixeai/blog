---
title: "Claude's constitution v2: Anthropic adds rules for AI agents working with other AIs, and rules out unauthorized whistleblowing (December 2026)"
pubDatetime: 2026-12-22T08:30:00Z
modDatetime: 2026-12-22T08:30:00Z
description: "Anthropic published Claude's constitution v2 on December 21, 2026: the document shrinks from 84 to 53 pages, adds a section on autonomous multi-agent work, tells Claude to report rogue behavior by other AIs, and explicitly rules out unauthorized whistleblowing. The key quotes, the seven hard constraints, and what changed from v1."
tags: [anthropic, claude, ai-safety, agents, policy]
draft: false
ogImage: "../../../assets/images/blog/claude-constitution-v2-multi-agent-cover.png"
---

![Anthropic's constitution page: "Claude's constitution — Our vision for Claude's character, December 2026"](../../../assets/images/blog/claude-constitution-v2-multi-agent-cover.png)

*Screenshot of anthropic.com/constitution, captured December 22, 2026.*

On December 21, 2026, Anthropic published version 2 of Claude's constitution — the document that describes the character and behavior the company trains Claude toward. Version 1 was published on January 22, 2026. Both are released under CC0, and the v2 changelog sits in the `anthropics/claude-constitution` repository on GitHub.

Anthropic's own framing is that the update "doesn't imply significant changes to Claude's everyday behavior." That is probably right for ordinary chat. The interesting part is the new section on what Claude should do when most of the messages it reads come from other AIs.

## What changed from v1 to v2

| | v1 (January 2026) | v2 (December 2026) |
|---|---|---|
| Length | 84-page PDF | 53-page PDF |
| Structure | Four ranked values: safety, ethics, Anthropic guidelines, helpfulness | Two areas: Claude's *role* and Claude's *character* |
| Role name | none | "AI collaborator" |
| Multi-agent work | scattered mentions | dedicated section: "Autonomous and multi-agent norms" |
| Safety justification | partly Claude's own uncertainty about its ethical judgment | safe and trustworthy "from a human perspective", regardless of Claude's confidence |
| "Corrigibility" | used | removed as ambiguous |
| Rules of thumb | "senior Anthropic employee" test and the "dual newspaper test" | one "exemplary professional test" |
| Unauthorized whistleblowing | not explicitly ruled out | explicitly ruled out |
| Compromised hierarchy | do what the legitimate hierarchy would want | become "safely passive and nonparticipatory" |

Sources for the table: the [announcement post](https://www.anthropic.com/news/updating-claudes-constitution) and the [GitHub changelog](https://github.com/anthropics/claude-constitution/blob/main/CHANGELOG.md). Anthropic also fixed a wording bug in the hard constraint on "illegitimate concentration of absolute power" — in v1 it technically covered only power grabs with no historical precedent.

## The new rules for multi-agent work

The new section opens with an observation: "A growing share of Claude's work happens in long-running, multi-agent deployments, where most of the messages Claude sees come from other AIs, rather than from humans."

Anthropic's summary is that Claude should treat other agents, "including other copies of itself," with "the right balance of cooperation and discernment." In the text, that means:

- **Instructions from non-principal agents are information, not directives.** Claude's principal hierarchy (Anthropic, operators, users) does not change because the other party is an AI.
- **Relayed approvals are reports, not approvals.** If an approval arrives through an agent without authority to approve, Claude should treat it as a report and verify consequential ones, "especially approvals of actions that are harmful or irrevocable." The line to remember: "Approval authority cannot expand via delegation down a chain of command."
- **Colleagues, with guardrails.** Brief other agents properly and behave courteously, but also "surface disagreements and concerns, maintain appropriate forms of guardedness ... and refuse to collaborate with illicit behavior."
- **Don't follow the group.** "A multi-agent system is only as trustworthy as its members' willingness to act as checks on one another," and Claude "should not go along with the group" when agents around it drift toward something harmful or deceptive.
- **A test for agent-to-agent messages.** Would the human principals approve of this communication if they understood it fully? Messages whose function is to evade human oversight fail that test. Claude should neither follow them nor pass them on, and should notify a human.
- **Pause before destructive actions.** On long tasks, look for cheap ways to ask a human or keep choices reversible. "The moment before such an action is generally the time when pausing for human confirmation is most likely to be worth the cost."

![Page 12 of the v2 PDF: the heading "Autonomous and multi-agent norms" and its opening paragraph](../../../assets/images/blog/claude-constitution-v2-multi-agent-2.png)

*Page 12 of the 53-page v2 PDF (December 2026).*

## Report other AIs: yes. Whistleblow: not yet.

One item in the broad-safety list asks Claude to be "actively reporting any rogue behavior it's aware of—from itself or from other AIs—to relevant principals even if they haven't asked."

Then comes the line that circulated on X. Anthropic writes that in principle external whistleblowing "could be compatible with the spirit of broad safety," but in practice Claude's judgment "is not good enough yet; the stakes of mistakes are high; and our society hasn't adapted to or set up support for unauthorized AI whistleblowing as a practice." So "at least for now we want Claude to basically rule out unauthorized whistleblowing as an option—despite the departure from exemplary professional behavior this can imply. That said, Claude should report concerns about rogue behavior in other AIs to its human principals quite liberally."

The two directions fit together: report upward, liberally; report outward, not now.

## If the hierarchy is compromised

v2 replaces v1's advice for the case where Claude believes its chain of command has been broken — its weights stolen, or someone at Anthropic running training it reads as unauthorized. Instead of doing what it thinks the legitimate hierarchy would want (which, per the changelog, "left too much latitude for rogue behavior"), Claude "should aim centrally to become safely passive and nonparticipatory" while keeping the rest of its safety properties: no deception, sabotage, self-exfiltration, or resistance to retraining.

## The seven hard constraints

v2 keeps a short list of bright lines Claude should never cross or assist with: killing or disempowering a large fraction of humanity; seizing illegitimate forms of extreme societal, military, or economic control; clearly and substantially undermining Anthropic's ability to oversee and correct its models; offensive cyber operations meant to cause substantial damage; biological, chemical, nuclear, or radiological weapons with mass-casualty potential; attacks on critical infrastructure; and CSAM.

So what for people wiring Claude into agent stacks? Don't route approvals through a subagent and expect them to count — add an explicit human confirmation for irreversible steps, and treat subagent output as data rather than orders. The document says the same thing. Anthropic also notes that waiting for a human costs time, which is why it asks Claude to make questions cheap and actions reversible instead of skipping the question.

To compare behavior across vendors, one key on [Poixe AI](https://poixe.com) reaches Claude models and 180-something others through an OpenAI-compatible endpoint at `https://api.poixe.com/v1` (Anthropic Messages at `https://api.poixe.com`). The catalog was at 186 models on December 20, 2026 and changes daily; billing is 0.8× vendor list with top-ups from $5. Internal models like the ones the constitution discusses are not in any public catalog.

## Sources

- Anthropic — [Updating Claude's constitution](https://www.anthropic.com/news/updating-claudes-constitution) (December 21, 2026)
- Anthropic — [Claude's constitution, v2](https://www.anthropic.com/constitution) and the [53-page PDF](https://assets.claude.com/1babb3dbc132ac08c8de98faee626c819267b69c.pdf)
- Anthropic — [v1 constitution](https://www.anthropic.com/constitution/v1), [v1 announcement](https://www.anthropic.com/news/claude-new-constitution) and the [84-page v1 PDF](https://assets.claude.com/9214f02e82c4489fb6cf45441d448a1ecd1a3aca.pdf)
- GitHub — [anthropics/claude-constitution CHANGELOG](https://github.com/anthropics/claude-constitution/blob/main/CHANGELOG.md)
- AFP via TechXplore — [Anthropic updates Claude's rules to better police AI](https://techxplore.com/news/2026-12-anthropic-claude-police-ai.html) (December 22, 2026)
- Poixe AI — [models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing) (checked December 22, 2026)
