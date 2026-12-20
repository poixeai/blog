---
title: "AutoGen archived: custom base_url, the model_info error, and migrating to Microsoft Agent Framework (2026)"
pubDatetime: 2026-12-20T14:05:00Z
modDatetime: 2026-12-20T14:05:00Z
description: "microsoft/autogen was archived on Nov 20, 2026. What still installs, how base_url plus model_info gets AutoGen talking to an OpenAI-compatible relay, the exact errors, and the Agent Framework equivalent (with the 1.26.1/1.26.2 supply-chain warning). Poixe AI example: https://api.poixe.com/v1, 186 models, list price × 0.8."
tags: [autogen, microsoft-agent-framework, openai-compatible, base-url, tutorial, python]
draft: false
ogImage: "../../../assets/images/blog/autogen-archived-agent-framework-base-url-cover.png"
---

![GitHub: microsoft/autogen archived on Nov 20, 2026](../../../assets/images/blog/autogen-archived-agent-framework-base-url-cover.png)

*github.com/microsoft/autogen, captured 2026-12-20: the yellow banner says the repository was archived by the owner on Nov 20, 2026 and is now read-only.*

AutoGen is done. On November 20, 2026, `microsoft/autogen` went read-only, and the README now opens with a red **Caution** box: "Microsoft is not providing bug fixes, security fixes, new features, or support for this project." The last PyPI release is still `autogen-agentchat 0.7.5` from September 30, 2025, and the last commit landed on November 12, 2026. The repo continues to collect stars — 62k at the time of writing — which tells you how much code still imports it.

![AutoGen README: Caution, project archived and no longer maintained](../../../assets/images/blog/autogen-archived-agent-framework-base-url-2.png)

*The archived README, captured 2026-12-20. Microsoft points new users to Microsoft Agent Framework and existing users to the migration guide.*

If your agents point at an OpenAI-compatible relay — say Poixe AI, which serves 186 model IDs at `https://api.poixe.com/v1` at 20% off list price with a $5 minimum top-up — nothing breaks today. But there are two client classes to keep straight, one error that catches almost everyone, and a supply-chain incident you should know about before you `pip install` the successor.

## What "archived" means for existing installs

- `pip install autogen-agentchat` still resolves to 0.7.5. Archiving does not yank packages.
- There will be no more fixes, security patches or answers to issues. Pull requests and issues are frozen.
- The README advises against production use: "AutoGen was developed for research and experimentation and as it transitions to archived, we continue to advise against production use."
- Pin exact versions in lockfiles; a floating `>=0.7` now only buys you risk.

## AutoGen custom endpoint: base_url plus model_info

`autogen-ext[openai]` ships `OpenAIChatCompletionClient`. For a non-OpenAI model it needs two things: `base_url` and `model_info`.

```python
from autogen_agentchat.agents import AssistantAgent
from autogen_ext.models.openai import OpenAIChatCompletionClient
from autogen_core.models import ModelFamily

client = OpenAIChatCompletionClient(
    model="deepseek-v4-flash",
    base_url="https://api.poixe.com/v1",   # stop at /v1
    api_key="sk-...",                      # or OPENAI_API_KEY
    model_info={
        "vision": False,
        "function_calling": True,
        "json_output": True,
        "family": ModelFamily.UNKNOWN,     # "unknown" — a plain string works too
        "structured_output": True,
    },
)

agent = AssistantAgent(name="assistant", model_client=client)
print(await agent.run(task="Reply with: ok"))
```

The constructor validates all of this before any request leaves your machine. `vision`, `function_calling`, `json_output` and `family` are required as of v0.4.7; a missing one raises `ValueError: Missing required field 'family' in ModelInfo. Starting in v0.4.7, the required fields are enforced.` `structured_output` currently only triggers a warning ("This field will be required in a future version of AutoGen"), so set it anyway. `model_capabilities` is deprecated and cannot be combined with `model_info`.

Two more failure modes worth knowing:

| Symptom | Cause | Fix |
|---|---|---|
| `ValueError: model_info is required when model name is not a valid OpenAI model` | ID like `deepseek-v4-flash` is not in AutoGen's built-in OpenAI model table | pass `model_info` |
| `ValueError: Missing required field 'family' in ModelInfo. Starting in v0.4.7, the required fields are enforced.` | incomplete `model_info` | add the missing keys |
| 400 about a `name` field in messages | provider rejects `name` on messages | `include_name_in_message=False` |

AutoGen's own docstring is candid: "Using this client for non-OpenAI models is not tested or guaranteed."

## Microsoft Agent Framework: base_url on two different clients

Microsoft Agent Framework (MAF) is the successor, and it reached 1.0 on April 3, 2026. The current Python release is `agent-framework 1.29.0` and `agent-framework-openai 1.19.1`, both published December 18, 2026; Python 3.11+ is required.

MAF keeps AutoGen's `OpenAIChatCompletionClient` name but splits the responsibilities:

| AutoGen | Agent Framework |
|---|---|
| `OpenAIChatCompletionClient` (Chat Completions) | `OpenAIChatCompletionClient` |
| — (no Responses client) | `OpenAIChatClient` (Responses API) |
| `AnthropicChatCompletionClient` | planned / use the provider package |
| `model_info` required for custom models | not required |

```python
from agent_framework import Agent
from agent_framework.openai import OpenAIChatCompletionClient

client = OpenAIChatCompletionClient(
    model="deepseek-v4-flash",
    base_url="https://api.poixe.com/v1",
    api_key="sk-...",
)

agent = Agent(name="assistant", client=client, instructions="Be brief.")
print(await agent.run("Reply with: ok"))
```

Which client to pick matters on a relay. Poixe's docs say the platform does no protocol conversion, and Responses is "only available when the model provider you want to call supports Responses itself." Chat Completions is the documented default and works across the catalogue, so use `OpenAIChatCompletionClient` for Claude, Gemini and DeepSeek IDs, and reserve `OpenAIChatClient` for models with a working `/v1/responses` path such as `gpt-6.3-astra`.

Defaults are quiet here. `OpenAIChatCompletionClient` reads the model from `OPENAI_CHAT_COMPLETION_MODEL` then `OPENAI_MODEL`; `OpenAIChatClient` reads `OPENAI_CHAT_MODEL` then `OPENAI_MODEL`; both read `OPENAI_BASE_URL` and `OPENAI_API_KEY`. If nothing supplies a model you get `SettingNotFoundError: Model must be specified via the 'model' parameter or the OPENAI_... environment variable.` Azure routing only kicks in when you pass `endpoint`/`credential` or when no OpenAI API key is available at all.

## Before you install: the 1.26.1 / 1.26.2 incident

On November 17, 2026, `agent-framework` 1.26.1 and 1.26.2 were uploaded to PyPI without authorization and contained credential-stealing code; Microsoft removed them and published an advisory (PYSEC-2026-4388). The repository was taken private as a precaution and made public again on November 30, with issues and pull requests still disabled. Only the Python meta-package was affected; 1.26.0 and earlier, the .NET packages and Semantic Kernel were not. Microsoft's post told users to pin `agent-framework==1.26.0` and labelled indicator files `agent_framework_meta.pth` / `af_runtime_diag.pth` in `site-packages`. Since 1.29.0 is the current release, pin the exact latest version rather than a range, and check lockfiles for 1.26.1 or 1.26.2 if you installed without a pin in mid-November.

## What Poixe charges behind that base URL

Vendor list price, then the platform discount. On 2026-12-20 that discount is 8.0折 (× 0.8):

| Model | List in / out per 1M | Poixe in / out per 1M |
|---|---|---|
| `gpt-5.6-luna` | $0.20 / $1.20 | $0.16 / $0.96 |
| `gpt-6.2-sol` | $2 / $10 | $1.60 / $8.00 |
| `gpt-6.3-astra` | $8 / $40 | $6.40 / $32.00 |
| `claude-sonnet-5-5` | $2 / $10 | $1.60 / $8.00 |
| `gemini-4-neon` | $3 / $15 | $2.40 / $12.00 |
| `deepseek-v4-flash` | $0.2985 / $1.194 | $0.24 / $0.96 |

`GET https://api.poixe.com/v1/models` returned 186 IDs on 2026-12-20; the site advertises about 106 free models and $5 minimum top-up. The primary endpoint carries a 120-second Cloudflare timeout, which matters for a multi-step AutoGen team: cap `timeout` under 120s or switch to the secondary endpoint (`https://api-eu-central-1-dc8.poixe.com`) for long turns.

## Migration checklist

1. Replace `OpenAIChatCompletionClient` import paths: `autogen_ext.models.openai` → `agent_framework.openai`.
2. Remove `model_info`; MAF does not ask for capability metadata.
3. Pick the chat or Responses client per model, not per framework default.
4. `AssistantAgent` → `Agent`; `model_client=` → `client=`; `system_message=` → `instructions=`.
5. Remember `Agent` is multi-turn by default while `AssistantAgent` was single-turn unless `max_tool_iterations` was raised.
6. Wrap tools with `@tool` instead of `FunctionTool`.
7. Pin `agent-framework==1.29.0` and verify the model ID with `GET /v1/models` before debugging anything else.

## Sources

- [microsoft/autogen](https://github.com/microsoft/autogen) (archived banner dated Nov 20, 2026; README Caution block; 62k stars) and [`README.md`](https://github.com/microsoft/autogen/blob/main/README.md)
- [AutoGen `_openai_client.py`](https://github.com/microsoft/autogen/blob/main/python/packages/autogen-ext/src/autogen_ext/models/openai/_openai_client.py) (`model_info` requirement, `base_url` docstring) and [`_model_client.py`](https://github.com/microsoft/autogen/blob/main/python/packages/autogen-core/src/autogen_core/models/_model_client.py) (`ModelInfo`, `validate_model_info`)
- [`autogen-agentchat` on PyPI](https://pypi.org/project/autogen-agentchat/) (0.7.5, 2025-09-30)
- [Microsoft Agent Framework 1.0](https://devblogs.microsoft.com/agent-framework/microsoft-agent-framework-version-1-0/) (April 3, 2026) and [AutoGen to Agent Framework migration guide](https://learn.microsoft.com/en-us/agent-framework/migration-guide/from-autogen/)
- [Microsoft Agent Framework repository update](https://devblogs.microsoft.com/agent-framework/microsoft-agent-framework-repository-update/) (Nov 25, 2026; 1.26.1 / 1.26.2 advisory, pinning advice) and [PYSEC-2026-4388](https://osv.dev/vulnerability/PYSEC-2026-4388)
- [MAF `_chat_completion_client.py` and `_chat_client.py`](https://github.com/microsoft/agent-framework/tree/main/python/packages/openai/agent_framework_openai) and [`agent-framework-openai` on PyPI](https://pypi.org/project/agent-framework-openai/) (1.19.1, 2026-12-18)
- [Poixe Docs — Base URL](https://docs.poixe.com/en/api-reference/introduction/base-url) and [Text API protocol compatibility](https://docs.poixe.com/en/api-reference/introduction/protocols)
- Poixe live checks on 2026-12-20: `GET https://api.poixe.com/v1/models` → 186 ids; price API (`backend.poixe.com/api/tool/price_v2`) discount 0.8 for the models above
