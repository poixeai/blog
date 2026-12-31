---
title: "Boswell v. Anthropic: the 56-page class action over Claude Desktop's Umber Finch device test (N.D. Cal. 3:26-cv-17205)"
pubDatetime: 2026-12-31T11:25:00Z
modDatetime: 2026-12-31T11:25:00Z
description: "Ryan Boswell (Texas, Claude Pro) and James Downey (Michigan, Max 20x then Ultra) sued Anthropic on December 30, 2026 over the Umber Finch device-fingerprinting program in Claude Desktop. The complaint pleads 11 claims under California, Texas and Michigan law and proposes an Installation Class and an Inspection Class covering US personal-plan users from December 15-27."
tags: [anthropic, claude, lawsuit, privacy]
draft: false
ogImage: "../../../assets/images/blog/boswell-v-anthropic-cover.png"
---

![Page 1 of the Boswell v. Anthropic class action complaint, filed December 30, 2026 in the Northern District of California, listing eleven causes of action and a jury trial demand](../../../assets/images/blog/boswell-v-anthropic-cover.png)

*Page 1 of the complaint: Case 3:26-cv-17205, Doc 1, filed 12/30/26, 56 pages, N.D. Cal. San Francisco Division. Source: Hall Attorneys.*

Two days after Anthropic published a support article saying it was removing a "fraud prevention test" from Claude Desktop, a proposed class action over the same program was filed in federal court in San Francisco. **Boswell et al. v. Anthropic, PBC**, No. 3:26-cv-17205, was filed on December 30, 2026 in the U.S. District Court for the Northern District of California. The complaint is 56 pages, docketed as ECF No. 1, and signed by Margot P. Cutter of Cutter Law and Nicholas Andrew Hall of Hall Attorneys (pro hac vice forthcoming).

## Who is suing, and over what

The plaintiffs are two paid individual subscribers.

- **Ryan Boswell** lives in Colleyville, Texas, paid for Claude Pro and used Claude Desktop on Windows in Texas. The complaint notes his December 19, 2026 billing date fell four days into the test.
- **James Downey** lives in Flat Rock, Michigan. He subscribed to Claude Max 20x at $200 a month — he kept nine receipts totaling $1,800 for March through November 2026 — and later moved to the Ultra plan. He canceled his subscription and removed the software after learning about the test.

Both say they never agreed to fingerprinting, and neither agreed to share chats or coding sessions for model training; Downey says he turned the training setting off repeatedly after finding it back on. The complaint's core allegation is that Anthropic shipped the **Umber Finch** component through routine updates whose release notes did not mention it, asked its own servers for permission to run instead of asking the customer, offered no setting to refuse it, and gave users a switch for model training while keeping the switch for the fingerprinting test to itself. "Plaintiffs call this spyware because Anthropic buried a reporting program inside a trusted application," paragraph 5 reads.

![Page 3 of the complaint, paragraphs 5 to 11, where the plaintiffs describe the program as spyware and lay out the harm they allege](../../../assets/images/blog/boswell-v-anthropic-2.png)

*Page 3 of the complaint, paragraphs 5–11: the "spyware" allegation and the plaintiffs' theory of why Anthropic kept silent. Source: Hall Attorneys.*

## The eleven claims

The cover page lists the causes of action:

1. Intrusion upon seclusion (California)
2. Invasion of constitutional privacy (California)
3. Computer data access and fraud (California)
4. Breach of the implied covenant of good faith and fair dealing
5. Fraudulent concealment
6. Unfair competition
7. Restitution in quasi-contract
8. Intrusion upon seclusion (Texas)
9. Harmful access by computer (Texas)
10. Intrusion upon seclusion (Michigan)
11. Violation of the Michigan Consumer Protection Act

A jury trial is demanded.

## The two proposed classes

The complaint defines the **Test Period** as December 15 through December 27, 2026, and a "Personal Plan" as a Free, Pro, Max or Ultra account under Anthropic's individual Consumer Terms. It then proposes:

| Class | Who it covers |
|---|---|
| Installation Class | US residents who used a paid Personal Plan on a US computer with an affected Claude Desktop build installed, and who lost paid use or spent money to verify, address or remove the installation |
| Inspection Class | US residents whose use of a Personal Plan on a US computer during the test led Umber Finch to actually obtain both a machine-specific identifier and at least one "configuration fact" |
| Reporting Subclass | Inspection Class members for whom Anthropic received a report |
| Texas and Michigan subclasses | Members of either class residing in those states |

The "configuration facts" listed are antivirus status, disk encryption, VPN or proxy use, remote access, employer or school management, and whether a particular tool used to disguise a device was present. The complaint adds that finding a setting was **off**, or a tool absent, is still an observation of the computer — and that a record showing only a request to begin the check does not qualify.

## What the lawsuit asks the court to do

Besides actual, compensatory and punitive damages, restitution and fees, the prayer for relief asks for orders that would:

- prohibit Anthropic from using the information to associate accounts, classify a user or device, or restrict access;
- require it to identify and correct continuing classifications derived from the inspection;
- segregate records under preservation duties and verify deletion once those duties end;
- require Anthropic, before any equivalent inspection, to say what it proposes to inspect, explain how it will use the results, and obtain **separate, informed permission** — and to honor a refusal without treating continued use, an update or an unrelated privacy setting as consent.

## Anthropic's side of the record

The complaint quotes Anthropic's own December 29 support article. Anthropic says the test ran in Claude Desktop from December 15 to 27, reached **fewer than 10%** of Free, Pro, Max and Ultra accounts using the app, never ran on Team, Enterprise, API accounts or Claude Code in the terminal, and did not read chats, documents or anything users typed. It listed what was collected: device identifiers including machine IDs, hardware serial numbers and TPM security-chip public keys (hashed on the computer before the report was sent); processor, memory, GPU and disk model; OS version, disk encryption and antivirus status; connection type including VPN or proxy; time zone, language and country; and whether the computer was remote-managed. Anthropic also said the code was "broader than the test required" and could have allowed access to data it did not collect, that it is deleting the data, and that the reversal ships in Claude Desktop 20.3155.2 (stable), 20.9373.0 (latest channel) or 19.39161.8 (staggered); similar code in the iOS and Android apps is off.

None of that is a court finding yet. The complaint contains allegations only, no class has been certified, and the plaintiffs' own counsel's page carries that disclaimer. The docket page the firm published listed only the complaint as of December 31.

## What this means if you just use the API

Anthropic's statement that the test never ran on **API accounts** is the part developers should read twice. If you call Claude models through an API gateway — Poixe AI carries `claude-opus-5-6`, `claude-sonnet-5-6`, `claude-haiku-5-5` and the rest of the `claude-*` IDs through the Anthropic Messages endpoint at `https://api.poixe.com` — the Umber Finch program is a Claude Desktop consumer-app issue, not something in your API path. The practical steps for Desktop users remain: update the app so the inactive code is removed (on Linux with apt, `sudo apt update && sudo apt upgrade`), and if you paid for a personal plan between December 15 and 27 and think you were in the test, keep your receipts, version numbers and any messages with Anthropic. The firm's own notice tells people not to send passwords, sign-in codes, API keys, private chats or log files in a first inquiry.

## Sources

- Hall Attorneys, [Anthropic Claude Desktop Privacy Class Action Complaint](https://www.hallattorneys.com/dockets/anthropic) (N.D. Cal. No. 3:26-cv-17205, ECF No. 1, filed 2026-12-30)
- Hall Attorneys, [Boswell et al. v. Anthropic, PBC — filing announcement](https://www.hallattorneys.com/news/anthropic-class-action) (2026-12-30)
- [Complaint PDF, 56 pages](https://www.hallattorneys.com/dockets/anthropic/01-complaint.pdf) (filed 2026-12-30)
- Anthropic, [Removing a fraud prevention test from Claude](https://support.claude.com/en/articles/19289096-removing-a-fraud-prevention-test-from-claude) (Claude Help Center, updated 2026-12-29)
- Poixe AI, [`/v1/models`](https://api.poixe.com/v1/models) (Claude model IDs checked 2026-12-31)
