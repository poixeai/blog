---
title: "Claude can now type for you in any app: quick write, live translation and voice in Claude Code (December 2026)"
pubDatetime: 2026-12-18T08:20:00Z
modDatetime: 2026-12-18T08:20:00Z
description: "Anthropic's December 17 update puts Claude's voice layer everywhere: quick write dictation in almost any desktop app, 60 dictation languages, live translation on one shared phone, task-running voice mode, and voice conversations in Claude Code. What each feature does, who gets it, and the privacy fine print."
tags: [claude, voice, claude-code, product-update]
draft: false
ogImage: "../../../assets/images/blog/claude-voice-quick-write-live-translation-cover.png"
---

![Claude voice update key art: a speech bubble with a sound wave](../../../assets/images/blog/claude-voice-quick-write-live-translation-cover.png)

*Anthropic's key art for the December 17 voice update. Image: claude.com.*

For the past two years "talking to Claude" meant opening a chat and holding a button. On December 17, 2026, Anthropic moved the voice layer out of the chat box: quick write lets you dictate into almost any app on your computer, live translation turns one phone into a two-way interpreter, and Claude Code on web and desktop now accepts voice conversations. Here is what actually shipped, who can use it, and the fine print.

![Claude Resources page: Talk instead of type with Claude in more apps and languages](../../../assets/images/blog/claude-voice-quick-write-live-translation-2.png)

*The announcement page on claude.com, dated December 17, 2026. Screenshot 2026-12-18.*

## quick write: dictation that lands in the app you are already using

The headline feature is **quick write**, in beta in the Claude desktop app on Mac, Windows and Linux. The flow is simple:

1. Turn quick write on in Claude desktop.
2. Click into the field where you want the text — an email, a chat, a document, a web form.
3. Hold the keyboard shortcut and talk. The text appears at the cursor, so nothing needs to be copied over from Claude.
4. Release to stop. Claude cleans up the transcript on the way in: "Let's meet at 3, actually, make it 4" becomes "Let's meet at 4."

There is a second shortcut for wording help. You can tell Claude what you want to say — "Tell him Thursday's fine, but could we do 2?" — and it drafts the reply for you to check and send. You can also select existing text and ask Claude to rewrite it, for example making a paragraph shorter or friendlier.

The privacy model is narrow by design. Quick write only listens while you hold the shortcut, and it does not take screenshots. If Claude needs to read text visible in your window that you have not selected, it asks first, unless you have set "always allow" for that app or site. Audio is not stored, but your requests and the cleaned-up dictations are saved as text. Anthropic says what you dictate or ask is not used to train its models unless it is flagged for safety review.

Availability: beta on Free, Pro, Max and Ultra plans — not on Team or Enterprise yet. It does not work in terminals or password fields, and if your computer is managed by IT, your admin may need to allow it first.

## More languages in dictation and voice mode

Alongside quick write, Anthropic widened the language support on every plan:

| Feature | Before | Now |
|---|---|---|
| Dictation | 23 languages | 60 languages |
| Voice mode | 15 languages | 50 languages |

Languages other than English are still in beta. If you have been waiting to dictate in something other than English, this is the update that makes it usable.

## Live translation: one phone between two people

Live translation is the most striking new trick. Two people who do not share a language hold **one phone** between them; Claude shows each translation on screen in the listener's language and reads it aloud. It is in beta on iPhone and Android for Pro, Max and Ultra plans, across all 50 voice-mode languages.

To start, open a chat in the Claude mobile app and ask something like "Help me talk with someone who speaks French." A card shows the two languages (tap to change one), you tell the other person that AI is translating and that the conversation will be saved as text, and tap Start. After that you just take turns talking — no tapping between turns.

The help centre is explicit about the limits: live translation counts toward your regular usage limits, uses the phone speaker even if headphones are connected, and the conversation lands in your chat history named after the two languages (you can share, rename or delete it, but cannot send new messages in it). After converting speech to text, Anthropic deletes the audio, even if you opted in to sharing voice recordings; live translation chats are not used for training. And Anthropic warns not to rely on it for medical, legal or emergency situations.

## Voice mode can now run tasks, not just chat

Voice mode used to be a conversation surface. It can now take a job — building a presentation, writing a document, updating a spreadsheet — and keep talking with you while it works. The translation of that for daily use: you can sketch what you need out loud and let Claude do the file work in the background.

## Voice comes to Claude Code

The piece developers will care about most landed earlier in the same week: **voice conversations in Claude Code**, in beta on web and desktop for Pro, Max, Ultra and Team plans. In a session, select **Talk to Claude** and start speaking; Claude Code keeps the session going, does what you asked and reports back. It works in both cloud and local sessions.

This is different from quick write. Quick write is a dictation shortcut for other apps; voice conversations in Claude Code are a voice channel into the coding agent itself — useful when you want to narrate a change while away from the keyboard, or talk through a task without typing. Anthropic's desktop docs cover the voice call flow under the Code tab.

## What to watch

Everything except the expanded language counts is labelled beta, so expect rough edges — particularly quick write versus managed corporate devices, and live translation's acoustic environment. Also note what did not change: Anthropic announced no separate pricing for any of these features; they sit inside the plans listed above. For developers building on Claude, the practical takeaway is smaller than the consumer headline: Claude Code now has a voice input path on web and desktop, while quick write is a desktop convenience rather than an API feature.

## Sources

- Anthropic, "Talk instead of type with Claude in more apps and languages" (December 17, 2026): https://claude.com/resources/articles/talk-instead-of-type
- Claude changelog, "Voice conversations in Claude Code": https://claude.com/changelog/voice-conversations-in-claude-code
- Claude Code desktop docs, talk to Claude in a voice call: https://code.claude.com/docs/en/desktop#talk-to-claude-in-a-voice-call
- Claude Help Center, "Use live translation": https://support.claude.com/en/articles/19080023-use-live-translation
- Claude Help Center, dictation and voice mode language lists: https://support.claude.com/en/articles/10065434-use-dictation-on-claude-mobile
