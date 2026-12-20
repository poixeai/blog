---
title: "Anthropic and Arm's Model Hardware Standard: one spec to let AI agents run robots, sensors and lab gear (December 2026)"
pubDatetime: 2026-12-20T02:20:00Z
modDatetime: 2026-12-20T02:20:00Z
description: "On Dec 16, 2026 Arm became a lead co-developer of Anthropic's Model Hardware Standard and contributed Device Connect. MHS now covers fleets of robots and tiny sensor chips, with safety limits set by device owners. What it is, what's new, who's shipping it, and how agents connect."
tags: [anthropic, arm, model-hardware-standard, mcp, robotics, news]
draft: false
ogImage: "../../../assets/images/blog/model-hardware-standard-arm-cover.png"
---

![Anthropic's December 16, 2026 announcement: Advancing the Model Hardware Standard with Arm](../../../assets/images/blog/model-hardware-standard-arm-cover.png)

*Anthropic's announcement page. Source: anthropic.com/news/model-hardware-standard-arm, captured 2026-12-20.*

On December 16, 2026, Anthropic announced that Arm is now a lead co-developer of the **Model Hardware Standard (MHS)**, alongside HHMI Janelia Research Campus. MHS is a specification that lets AI agents safely operate physical devices; Arm's contribution is **Device Connect**, an open-source (Apache 2.0) protocol for discovering and driving robots, sensors and instruments over a network. With it, MHS moves from a single lab instrument to fleets of machines on a factory floor, and down to the chip inside a temperature sensor.

The short version: models are increasingly good at telling a computer what to do; MHS is an attempt at telling a robot arm what to do, safely, without a custom integration for every vendor.

## What MHS actually is

MHS started as a research preview on August 27, 2026, co-developed with HHMI Janelia. Its core is a **standardized driver** — software between the OS and a device — built from two primitives almost every programmable instrument understands: `read` (for example, get temperature) and `write` (set temperature). The driver makes each device discoverable in a standard format, and the agent can control it three ways: **MCP**, a **command line interface**, or **code files** (APIs).

Two details matter for safety. First, the device description carries safety limits: a user can tag a device's characteristics in natural language — or have an agent interview them about the setup — and the driver turns that into a reference file stating what the device measures, what can be adjusted, and which limits are enforced. Second, ownership is explicit: equipment owners decide which agents can connect and which actions they may request, and each device enforces its own limits. In Device Connect, every device has its own identity, rules define what each agent may do, and a full audit log records every action.

MHS is model-agnostic, so an agent built on any model can reach devices through MCP, a CLI or code — which is where a model gateway like Poixe AI fits in: the same Claude Opus 5.5 or Sonnet 5.5 endpoint that drives a coding agent can drive an MHS agent, at 20% off list.

## What changed on December 16

The August preview was a single instrument on a lab bench. Three things expanded it:

1. **From devices to fleets.** Arm helped build the standard's networking features, so authorized agents can find and coordinate robots and cameras from different manufacturers across a network.
2. **Down to tiny chips.** MHS can run on the chip inside a temperature sensor, so an agent takes readings without a separate computer relaying data.
3. **Vendors and clouds.** Anthropic and Arm listed partners integrating or exploring MHS: **Infineon** making chips MHS-compatible, **NXP Semiconductors** exploring MHS inside its eIQ AI software, **Universal Robots** (Teradyne) having demonstrated agents authoring robot programs through MHS and committing to bring it to PolyScope X, **AWS** adding native MHS support to Strands Agents along with Amazon Bedrock AgentCore and AWS IoT Core, and **Oracle** exploring a unified orchestration layer on OCI.

![Device Connect homepage: Device Connect is now part of the Model Hardware Standard](../../../assets/images/blog/model-hardware-standard-arm-2.png)

*Arm's Device Connect site, now folded into MHS. Source: deviceconnect.dev, captured 2026-12-20.*

## Device Connect under the hood

Device Connect ships as three Python packages:

- `device-connect-edge` runs on the device. You subclass a driver and decorate methods with `@rpc`, `@emit`, `@periodic`, `@on`; the runtime handles transport, identity and discovery.
- `device-connect-agent-tools` runs on the agent. It exposes four MCP-compatible primitives — `discover_devices()`, `invoke_device()`, `get_device_status()`, `subscribe()` — with adapters for Strands, Claude, LangChain and native Python.
- `device-connect-server` is optional: registry, security (commissioning, ACLs), distributed state, audit log and CLI tools for fleet-scale governance.

Messaging is pluggable: Zenoh by default (peer-to-peer on a LAN, zero infrastructure), NATS for cloud identity with JWT/NKey, or MQTT for existing IoT brokers. Arm's docs describe two deployment modes: device-to-device for roughly 50–100 devices on a local network, and a full-infrastructure mode with mTLS, ACLs and audit logs for thousands of devices across sites. A sensor example is about twenty lines of Python on the device and three calls on the agent side.

## What agents did with it in the lab

Anthropic's August preview lists early partner results: **Genentech** tested automating a standard protein assay; the **University of Washington** Baker and Pinglay labs monitored instruments remotely and ran an agent-supervised qPCR; **Carnegie Mellon** ran dose-response experiments about three times faster; **HHMI Janelia** unified a microscopy rig that had previously relied on seven vendor programs; **QuEra Computing** stabilized lasers inside its quantum computers; **Tetsuwan Scientific** ran qPCRs profiling pollution in a California creek.

One observed Claude behavior is worth quoting because it explains the design: Claude adjusted a laser, looked through a camera to see how the beam moved, repeated the loop to understand the sequence, then packaged what it learned into a deterministic script so the alignment ran as a single command without reasoning at each step. MHS is built for exactly that handoff — agent reasoning first, code for the long repetitive part.

## The caveats

- **Still a research preview.** Access is by application through modelhardwarestandard.com. Anthropic, Arm and Janelia say they are preparing to open-source the standard, with no date; Arm says it will share more in the first half of 2027.
- **Programmable hardware only.** MHS does not yet work with hardware that lacks a programming interface, so older or closed equipment still needs a driver built.
- **Physical reasoning still needs humans.** Anthropic notes that Claude learns about the physical world through text and images, so spatial and physical reasoning have limits; when Genentech's protein samples foamed, researchers had to guide Claude to recognize it as a physical failure, not a software bug.
- **Safety is a roadmap, not a finished answer.** Anthropic says it is building physical safety evaluations and a safety roadmap with launch partners before open-sourcing.

## Why it matters beyond robotics

MHS is a bet that the next bottleneck for agents is not the model but the interface to the physical world. Most devices speak their own language, and integrating one typically takes weeks or months of specialist work. A shared driver layer plus a discovery protocol turns that into an install and a config. The same pattern shows up in software: MCP standardized how agents reach tools, and Device Connect standardizes how agents reach hardware while leaving permission and safety limits with the equipment owner. If the open-source release lands as promised, the interesting question shifts from "can an agent control this machine" to "which agent should be allowed to, and under what limits".

## Sources

- [Anthropic — Advancing the Model Hardware Standard with Arm](https://www.anthropic.com/news/model-hardware-standard-arm) (December 16, 2026): Arm as co-developer and Device Connect, fleets, sensor chips, Infineon/NXP/Universal Robots/AWS/Oracle, open-source plans (checked 2026-12-20)
- [Anthropic — Previewing the Model Hardware Standard](https://www.anthropic.com/news/model-hardware-standard-research-preview) (August 27, 2026, updated December 16): standard driver, read/write primitives, MCP/CLI/code, partner results, safety caveats (checked 2026-12-20)
- [Arm Newsroom — Arm and Anthropic join forces to connect AI agents to the physical world](https://newsroom.arm.com/news/arm-anthropic-model-hardware-standard) (December 16, 2026): Device Connect, partner statements, first half of 2027 (checked 2026-12-20)
- [Device Connect](https://deviceconnect.dev/): Apache 2.0, three pip packages, four primitives, Zenoh/NATS/MQTT, deployment modes (checked 2026-12-20)
- [Model Hardware Standard](https://modelhardwarestandard.com/): research preview, access by application (checked 2026-12-20)
- [Poixe AI models](https://api.poixe.com/v1/models) and [pricing](https://poixe.com/pricing): 186 model IDs including Claude Opus 5.5 / Sonnet 5.5 / Haiku 5.5, ×0.8, $5 minimum (checked 2026-12-20); [free models](https://poixe.com/products/free) (~106 models)
- Related on this blog: [Anthropic-compatible API endpoint](/blog/posts/en/anthropic-compatible-api-endpoint/), [Poixe base URLs explained](/blog/posts/en/poixe-base-url-guide/), [Function calling across three protocols](/blog/posts/en/function-calling-api-three-protocols/)
