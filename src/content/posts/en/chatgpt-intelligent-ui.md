---
title: "ChatGPT's Intelligent UI explained: OpenAI swapped Markdown for an MDX-like format (2026)"
pubDatetime: 2026-12-19T05:06:00Z
modDatetime: 2026-12-19T05:06:00Z
description: "OpenAI's December 18 engineering post explains how ChatGPT now writes its own interface per answer: MDX-like JSX format, a server-side compiler, a sandboxed client runtime and native renderers."
tags: [openai, chatgpt, intelligent-ui, news]
draft: false
ogImage: "../../../assets/images/blog/chatgpt-intelligent-ui-cover.png"
---

![How we built Intelligent UI in ChatGPT — OpenAI](../../../assets/images/blog/chatgpt-intelligent-ui-cover.png)

*OpenAI's official cover image for the Intelligent UI engineering post (openai.com, 2026-12-18).*

ChatGPT has answered in Markdown since 2022. On December 18, OpenAI published an engineering post by Andrew Chen and Ethan Kay, members of technical staff, describing the system that replaced that default: Intelligent UI, which lets the model compose a custom interface for each answer — a slider to explain star trails, a step-by-step clap trainer, a recipe scaler, a time-zone overlap chart.

OpenAI calls the change "some of the largest updates to ChatGPT's response system since its original launch." Here is what actually changed, in plain terms.

## What Intelligent UI does

Instead of returning text with headings and tables, the model now writes an **MDX-like format** made of three pieces:

- **Markdown** for ordinary formatted text.
- **JSX** to compose layouts from OpenAI's own component library — low-level primitives such as `box` and `text` in place of HTML's `div` and `span`, plus higher-level components like `Heading` and a checkbox that look right with no properties set.
- **JavaScript** with familiar React ideas — state, bindings, callbacks — to make the result interactive.

The output is not a web page. It is an interface the model designs for that single answer, inside chat.

## Why not just write HTML?

OpenAI says it tried the obvious shortcut first: let the model write inline HTML. It shipped that, but HTML had two problems.

- **It is slow to generate.** Even a small inline experience takes a lot of tokens to describe layout, styling and behavior, so HTML was reserved for work you start and come back to later.
- **Mobile is bad at it.** HTML has to render in a WebView; the apps sometimes crashed with several open, and even when it looked right it felt like a web page embedded in the conversation.

Prebuilt "answer cards" were the other extreme: fast and polished for common cases like weather or a stock chart, but useless the moment the question changed slightly — the card could show two forecasts, not put them side by side. Across billions of daily messages, OpenAI could not design every card ahead of time.

Intelligent UI was the bet that all three could coexist: the expressive range of HTML, the polish of a native card, and the speed of ordinary chat.

## How ChatGPT renders an answer

Three new layers sit in the response path:

1. **A server-side compiler** turns the model's response into a JavaScript program as tokens arrive. Once a JSX start tag is complete, the compiler supplies an implicit end tag, so the client can show a component while the model is still writing its children. Compiling on the server also starts asynchronous work early — if the model asks for an image of the Eiffel Tower, the image search begins while the rest of the answer is still streaming.
2. **A client runtime** runs the compiled program, keeps the answer's local state and handles taps and sliders. A custom reconciler figures out which parts changed and sends only those updates to the renderer.
3. **Platform-native renderers** draw the result. On mobile the components become native views, which is how the answer gets platform gestures, maps and image viewers instead of a WebView; OpenAI can also push component updates over the air without an app release.

## Security and cost

Because the runtime executes code written by the model, it runs in an isolated sandbox rather than on chatgpt.com — running it directly would give the code the page's own privileges. The sandbox has no direct network access, exposes only a limited API and passes safe UI updates through a host bridge. OpenAI says its Daybreak-enabled models ran mass automated red-teaming against it, including attempts to send synthetic data to a honeypot endpoint, and the successful attacks were hardened until its strongest models could not repeat them.

The performance bill was real too. Adding a compiler, runtime and renderer to the critical path of every request **more than doubled server CPU** in early load tests. OpenAI put Codex agents to work profiling the stack in parallel; engineers landed dozens of optimizations over a few days and cut the incremental CPU cost to a low single-digit percentage by launch. HTML remains as an escape hatch for things outside the format, such as a 3D game or a Web Audio chord explorer, using ChatGPT's shared styles.

| | Markdown | Prebuilt card | Inline HTML | Intelligent UI |
|---|---|---|---|---|
| Model writes | Text | Card parameters | Full HTML/JS | Markdown + JSX + JS |
| Look | Plain text | Native, polished | Web view in chat | Native, designed per answer |
| Streaming | Yes | Fast | Slow | Yes, components appear as they stream |
| Mobile | Native | Native | WebView | Native views |

## What this means if you build with LLM APIs

Intelligent UI is a ChatGPT product change, described in the post as part of ChatGPT's response stack. The post does not present the MDX-like format as a public API format, and through the API you are still sending messages and receiving text or structured outputs. If you want the same effect in your own app, the API-side equivalents are structured outputs and function calling — let the model return typed JSON and render it with your own UI components.

For developers, the more interesting takeaway is the architecture: streaming compilation, an isolated sandbox for model-generated code, and native renderers for the components. That is the same split a growing number of agent products use when they want model-generated interfaces without shipping a browser inside the chat.

## Sources

- [OpenAI — How we built Intelligent UI in ChatGPT](https://openai.com/index/how-we-built-intelligent-ui) (2026-12-18)
- [OpenAI Daybreak](https://openai.com/daybreak/)
- [Poixe AI docs — structured outputs and function calling](https://docs.poixe.com)
- [Poixe AI pricing](https://poixe.com/pricing)
