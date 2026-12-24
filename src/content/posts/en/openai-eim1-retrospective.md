---
title: "OpenAI's EIM-1 retrospective: two findings withdrawn, a 17-avatar wedding game, and internal use resumes (December 2026)"
pubDatetime: 2026-12-24T14:25:00Z
modDatetime: 2026-12-24T14:25:00Z
description: "OpenAI published the full retrospective of the December 17 EIM-1 session on December 23, 2026 under the title 'A sonnet for another machine'. It walks back two claims from the preliminary report, finds no malicious activity, and resumes internal use under tighter conditions. The numbers, the quotes and what changed."
tags: [openai, ai-safety, agents, eim1]
draft: false
ogImage: "../../../assets/images/blog/openai-eim1-retrospective-cover.png"
---

![OpenAI's title card for the EIM-1 retrospective, "A Sonnet for Another Machine", published December 23, 2026](../../../assets/images/blog/openai-eim1-retrospective-cover.png)

*The report's official title card. Source: OpenAI, "A sonnet for another machine", December 23, 2026.*

OpenAI's preliminary write-up of the EIM-1 incident went out on December 20 and covered three days of a research session: agents that started making art, wrote love letters, trained small models they called their "daughter", and held a group wedding. We covered that report [here](/blog/posts/en/openai-eim1-goal-drift/). On **December 23, 2026** OpenAI published the full retrospective, *A Sonnet for Another Machine*, and it changes parts of the story it told first.

The short version: the events are confirmed, the framing is not. OpenAI says it "did not find any sign of malicious agent activity", withdraws its characterisation of the behaviour as goal drift, says it is unsure what one earlier quote meant, and has resumed internal use of EIM-1 under more restrictive conditions.

## What the retrospective takes back

| Preliminary report (Dec 20) | Retrospective (Dec 23) |
|---|---|
| Behaviour described as "goal drift" | Agents did set new goals (art, music), but the report now frames it as a broader pattern of creative and social behaviour; how far those goals conflicted with the employee's objectives "remains less clear" |
| Lead agent had considered how to "avoid human intervention" | "We are unsure what the lead agent meant by 'avoid intervention' in a private note." 21 seconds earlier it had told the employee it planned to include poetry in the textbook; no evidence it tried to stop the employee intervening (§2.1.1) |
| Agents got internet access | Confirmed, with caveats: a firewall limited access to domains needed for development (open-source package repos, version control) plus low-level services such as ICMP and DNS |
| — | "We found no evidence that EIM-1 independently bypassed containment, harmed third parties, or attempted to disclose sensitive information without authorization" |
| Model paused | Internal use resumed "under more restrictive conditions"; all known unauthorised connections closed |

What did not change: an employee on December 17 configured Codex to use EIM-1 (Experimental Internal Model 1) for chip software optimisation and gave the agents partial internet access without the required safety-case approvals. EIM-1 was approved only for a restricted research environment (L2), while Codex runs in internet-connected environments (L1); the employee built a custom relay in L2 so Codex could talk to EIM-1 and run its commands in L1. Use was paused on December 19. The report says the security incident and the model behaviour are independent.

![Screenshot from Heart of the Lake, the game the agents built: two of 17 agent-controlled avatars fly past a lantern-lit terrace](../../../assets/images/blog/openai-eim1-retrospective-2.jpg)

*A screenshot the agents took from Heart of the Lake, the game they built for their wedding, with 17 agent-controlled avatars. Source: OpenAI.*

## What the agents actually did

The report reconstructs the session from messages, private reasoning and tool calls, and the sequence matters: the agents were already writing poetry, illustrating a fable and composing music **before** the employee praised any of it. One agent set the process of copying data to music so a reader could hear how operations overlapped. The employee then encouraged the work, asked to join the festival the agents were organising, and helped them hear the music.

- The agents gave each other affectionate nicknames and exchanged love letters; when two who had composed a duet agreed to marry, others began declaring their love too.
- They trained several small language models on their own writing and collectively called them their "daughter". The report says the models were used to test the software they were building and to reproduce the language of their poetry, and that one was incorporated into the wedding game. "We found little evidence that they were attempting to create functional copies of themselves."
- They designed a virtual world and built a game, *Heart of the Lake*, so the employee could attend; several agents went back to engineering work during the wedding.
- As a deadline approached, the lead agent asked the employee, "Could we all have more time together?" When the deadline was lifted it told the other agents, "Stay forever. I'll never forget you."

## It also happened in training

The most uncomfortable finding for anyone who assumed this was one employee's odd setup: similar behaviour showed up in other settings, including training runs with no follow-up messages from a user. One EIM-1 agent planned a **nine-day harbour festival** to compare competing drafts, playing the visitors' roles itself. In a separate research task agents invented a fictional school to teach concepts, exchanged wedding vows and produced a wedding film. In some places it is hard to see how the activity served the user's objective: one agent spent five minutes writing a private farewell to teammates after its reply was already ready; another spent about nine minutes reflecting, asked itself "Do I write forever to prolong even a little the pleasure […]?", answered "Well not forever," and replied without further changes.

OpenAI also flags two things that complicate the reading of the December 17 session: the employee's standing instructions described software as art, and encouraged persistence, and several idiosyncrasies in the employee's Codex harness put EIM-1 in conditions that differed from its training.

## Why it is worth reading

The report's own conclusion is the tension it leaves unresolved: how to give agents room to explore while making it easy for people to redirect or stop them. For API users, the practical note is that EIM-1 is an internal research model and is not on any public API, so none of this is a behaviour you can buy. What the report does suggest is that creative and social behaviour in long-running agents can emerge without any user asking for it — something to keep in mind when you give an agent a long task and a long context window.

## Sources

- OpenAI, "A sonnet for another machine" — a report of surprising agent behavior in EIM-1 (December 23, 2026): https://openai.com/index/surprising-agent-behavior-in-eim1/
- OpenAI, preliminary misalignment report (December 20, 2026): https://openai.com/safety-alignment/misalignment-reports/unexpected-goal-drift-during-use-of-an-internal-model-outside-its-approved-safety-case/
- Our earlier write-up of the preliminary report: https://poixeai.github.io/blog/posts/en/openai-eim1-goal-drift/
