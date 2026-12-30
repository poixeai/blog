---
title: "OpenAI Zero Data Retention now runs through Private Safety Processing: what ZDR with PSP changes for API customers, and which models require it (December 2026)"
pubDatetime: 2026-12-30T00:15:00Z
modDatetime: 2026-12-30T00:15:00Z
description: "OpenAI's Zero Data Retention for API customers now works through Private Safety Processing (ZDR with PSP): flagged prompt/response pairs are encrypted and stored in the customer's own S3, Azure Blob, GCS or OCI bucket, reviewed offline in a hardware-attested runtime. Projects on ZDR or Modified Abuse Monitoring must enable PSP before calling GPT-6 Cyber and GPT-6.2 Cyber. Here is the setup, the 30-day rule and the traps."
tags: [openai, zdr, private-safety-processing, api, data-privacy]
draft: false
ogImage: "../../../assets/images/blog/openai-zdr-private-safety-processing-cover.png"
---

![OpenAI Private Safety Processing Overview technical white paper, published 26 October 2026](../../../assets/images/blog/openai-zdr-private-safety-processing-cover.png)

*The official Private Safety Processing white paper (published 26 October 2026), rendered from page 1 of the PDF.*

"Zero Data Retention" used to mean OpenAI keeps nothing. In December 2026 it means something narrower: OpenAI keeps nothing, but encrypted safety records now live somewhere — usually a bucket you own. That mechanism is called **Private Safety Processing (PSP)**, and if your OpenAI project is approved for Zero Data Retention (ZDR) or Modified Abuse Monitoring (MAM), you are now expected to configure it before calling at least two model IDs.

## How the program changed

OpenAI previewed Private Safety Processing on August 19, 2026 and updated that same announcement on September 22 to confirm a phased rollout to API customers. The 14-page technical white paper landed on October 26. The reason is stated plainly: as models take on longer tasks, some risks only show up across multiple interactions, and old ZDR-compatible safety systems only looked at one request at a time. PSP is how OpenAI checks patterns across related interactions without giving its own staff access to the content.

The developer guide, as checked on December 30, 2026, lists exactly two model IDs that require PSP on ZDR/MAM projects:

| Model | Model ID |
|---|---|
| GPT-6 Cyber | `gpt-6-cyber` |
| GPT-6.2 Cyber | `gpt-6.2-cyber` |

Projects with standard data retention do not need PSP. Access to those two Cyber models is itself gated by OpenAI's Daybreak Red approval program, per the December 21 announcement — PSP is the extra step if you want them under a ZDR or MAM project.

## The three promises

1. **Customers control their content.** Safety records are written to a bucket you own in AWS S3, Azure Blob, Google Cloud Storage or OCI Object Storage (or delivered through your own HTTPS endpoint), in a region that matches your data residency.
2. **No human review.** The only workload allowed to decrypt is a hardware-attested Safety Review Runtime that disables human access. Only bounded safety signals and operational metadata leave it in plaintext.
3. **Safety only.** Retained content cannot be used for training and cannot be shared with other OpenAI groups or partners.

## What actually gets stored

The guide describes two flows. When a prompt-and-response pair is selected — by a safety classifier referral or an approved sampling policy; a referral is not a policy violation — it is encrypted and written asynchronously to your regional storage without blocking inference. OpenAI keeps an index entry with operational metadata and a storage reference, not a copy of the content; the white paper says the index entry is deleted after 30 days.

Encryption is two layers: OpenAI-managed HPKE inside, and an optional customer-managed outer layer through Enterprise Key Management (EKM). OpenAI recommends enabling EKM: its inner key alone cannot decrypt a stored record, and revoking your EKM authorization stops future decryption — though it does not delete records already written or undo completed processing. A separate "PSP decryption" feature lets you decrypt records with an asymmetric key you hold in your own KMS; it has to be activated with your OpenAI contact, and existing records are not retroactively converted.

Offline, the asynchronous safety pipeline pulls the encrypted record back from your storage and tries to decrypt it inside that attested runtime. The reviewer prompt and output schema are designed so the model never emits raw content; only predefined signals and metadata leave the runtime.

![Official OpenAI diagram: API request and retention flow in Private Safety Processing](../../../assets/images/blog/openai-zdr-private-safety-processing-2.png)

*From the OpenAI docs: the protection path encrypts the record, the customer storage gateway writes it to the customer-owned bucket, and OpenAI keeps only a metadata index.*

## What setup actually costs you in work

PSP is enabled **per project**. An organization already approved for ZDR can turn it on in the API console: Organization settings > Data controls > Data retention > Connect storage, pick AWS, Azure, GCP or OCI, select the project, and choose "Zero Data Retention with Private Safety Processing" (or the MAM equivalent) as the base policy. Then click Connect and validate. Teams doing it via the Management API need an organization Admin API key — project inference keys do not work. A third option exists for per-customer routing: a custom HTTPS endpoint registered on the project, with three signed callback routes (`/v1/validate` plus read/write) and a `signing_secret` shown only once.

The setup per cloud is real infrastructure work, not a checkbox. For AWS you create a dedicated bucket with ACLs off and public access blocked, a lifecycle rule expiring objects under the `openai/` prefix at 30 days, an IAM policy limited to that bucket, and an IAM role whose trust policy pins `sts:ExternalId` to your OpenAI project ID. Azure needs a `StorageV2` account, a private container tagged with your `openai_organization_id`, and two role assignments for OpenAI's `CSG - Azure Blob Storage Prod` service principal. GCP uses a workload identity pool with an attribute condition pinned to OpenAI's fixed subject; OCI uses bucket tags plus a policy scoped to `openai/<org>/<project>/*`. The custom endpoint path is more work again: you deploy the callback routes, verify OpenAI's signatures yourself, and add a routing key to Responses API requests.

After registration, validation status can be `pending`, `validated` or `unhealthy`, and the help center is explicit that seeing `Validated` for the storage connection *and* the PSP retention policy is the finish line — registering storage alone does not finish setup. A "Refresh" only reloads saved status; it does not re-test the connection. Common runtime errors include `401 customer_storage_not_ready` and `503 external_storage_validation_unavailable`.

## The traps nobody reads until something breaks

- **PSP is a project-wide policy.** Once enabled, it applies to *all* API traffic in that project, including models that do not require PSP. If you want plain ZDR for ordinary models, route those requests through a separate project.
- **The 30-day retention is on you.** Your lifecycle rule must keep encrypted records for at least 30 days; if it deletes them sooner, safety review breaks.
- **Disconnecting the last storage connection resets the project's retention policy** to the organization default, and models that require PSP may become unavailable. Disconnecting does not delete anything in your bucket.
- **PSP is not ZDR, and not the same as "Private Retention".** The data-controls page also lists Private Retention with Private Safety Processing (formerly Eyes Off) and Safety Retention, where OpenAI may retain content in its own infrastructure for flagged traffic. Only ZDR with PSP puts the records in your bucket.
- **ZDR-eligible endpoint limits still apply.** With ZDR on, `store` is always treated as `false` for `/v1/responses` and `/v1/chat/completions`; features like the 2h/8h background completion windows still briefly store application state; hosted video processing makes a temporary copy that is deleted after each read; and images detected by the CSAM classifier are retained for manual review even under ZDR or PSP.
- **No published PSP fee.** The guide documents no separate charge for PSP itself — the cost is your cloud storage, requests and the engineering time to wire the bucket and validate it.

## If you call OpenAI through a relay like Poixe

A data-control architecture that requires your own cloud bucket, your organization's KMS, and per-project validation is something an API relay cannot provide on your behalf — ZDR with PSP is an OpenAI-direct, org-level control. For what it's worth, Poixe's `/v1/models` (188 model IDs on December 30, 2026) does not list `gpt-6-cyber` or `gpt-6.2-cyber` at all; it carries the general-purpose GPT-6.x lineup (`gpt-6.3-astra`, `gpt-6.2-sol`, `gpt-6.1-terra`, `gpt-6-luna` and others) at 8.0 折 with a $5 minimum top-up. So the split is simple: if your contract or regulator requires ZDR, set up PSP directly with OpenAI; if you only need cheap access to frontier models, a relay is fine — just don't call it "zero retention".

## Sources

- OpenAI: Offering Zero Data Retention for frontier models (preview 2026-08-19, updated 2026-09-22): https://openai.com/index/offering-zero-data-retention-for-frontier-models
- OpenAI developer guide: ZDR with Private Safety Processing (models requiring PSP, setup, troubleshooting), checked 2026-12-30: https://developers.openai.com/api/docs/guides/private-safety-processing
- OpenAI developer guide: Data controls in the OpenAI platform (ZDR, Private Retention with PSP, Safety Retention): https://developers.openai.com/api/docs/guides/your-data
- OpenAI Help Center: Getting started with ZDR with Private Safety Processing: https://help.openai.com/en/articles/20001595-getting-started-with-zdr-with-private-safety-processing
- Private Safety Processing technical white paper (public PDF, published 2026-10-26): https://openaiassets.blob.core.windows.net/$web/pdf/c7284810-2252-462f-803e-075b0c95bccb/psp-whitepaper.pdf
- OpenAI Enterprise Key Management overview: https://help.openai.com/en/articles/20000943-openai-enterprise-key-management-ekm-overview
- Poixe Blog: GPT-6.2 Cyber is Daybreak Red only (December 2026): https://poixeai.github.io/blog/posts/en/gpt-6-2-cyber/
- Poixe AI model list and pricing, checked 2026-12-30: https://api.poixe.com/v1/models , https://poixe.com/pricing
