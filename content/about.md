+++
title       = "About"
description = "About the author, the tools I made, and a disclaimer."
menu        = "main"
+++

Hey, thanks for stopping by.

I am Przemek, and this is where I keep my engineering notes, mostly on performance, the command line, and how the web actually moves bytes.

I work as a Cloud Architect and Lead Platform Engineer. At work or at home, I find it hard to walk away from something broken until I understand it and can put it back together. Most posts here are notes from one of those repairs, which is also where the subtitle comes from. <i lang="ar-Latn">al-jabr</i> (<span lang="ar" dir="rtl">الجبر</span>) is the Arabic word that gave us "algebra", and it means the reunion of broken parts.

Outside of work, my hobbies are home automation, language learning, and travel. I enjoy home automation enough that I went and got certified by both [Ampio](https://ampio.com) and [KNX](https://www.knx.org). Most of the projects below came out of that and out of making my Mac fit the way I work.

## Things I made

### macOS apps

- [MicGuard](https://github.com/pszypowicz/MicGuard) - a menu bar app that stops Bluetooth headphones from taking over my default microphone.
- [cyclist](https://github.com/pszypowicz/cyclist) - a text-only app switcher in the style of alt-tab.
- [BrightSync](https://github.com/pszypowicz/BrightSync) - copies the brightness of the built-in display to external displays over DDC/CI.
- [sequester](https://github.com/pszypowicz/sequester) - an SSH agent that keeps keys in the Secure Enclave and sets forwarding rules per key.
- [TrackpadKit](https://github.com/pszypowicz/TrackpadKit) - a trackpad gesture recognizer for AppKit, built on raw touch events. I use it in [my fork of Ghostty](https://github.com/pszypowicz/ghostty).

### Terminal tools

- [pager](https://github.com/pszypowicz/pager) - macOS notifications that focus the right window on click and clear themselves, sent from a shell or a tmux hook. I wrote about it in [this post](/p/an-on-call-pager-for-claude-code-sessions-in-tmux/).
- [afm-summarize](https://github.com/pszypowicz/afm-summarize) - summarizes stdin into one short sentence with Apple's on-device Foundation Models.
- [optiprime](https://github.com/pszypowicz/optiprime) - a terminal UI that keeps a directory of Azure DevOps repositories in sync.

### Claude Code

- [claude-skills](https://github.com/pszypowicz/claude-skills) - a small plugin marketplace with the skills I use day to day, for Azure DevOps, Swift, Go and git worktrees.

### Home Assistant

- [ampio-homeassistant](https://github.com/pszypowicz/ampio-homeassistant) - an integration for the Ampio smart home system.
- [ampio-mqtt](https://github.com/pszypowicz/ampio-mqtt) - the async Python client that the integration uses to talk to Ampio over MQTT.
- [siipet-homeassistant](https://github.com/pszypowicz/siipet-homeassistant) - an integration for SiiPet LitterLens litter box cameras.
- [scene_state](https://github.com/pszypowicz/scene_state) - tracks whether a scene is active.
- [state-card-feature](https://github.com/pszypowicz/state-card-feature) - shows the entity state inside a card.

### My setup

- [dotfiles](https://github.com/pszypowicz/dotfiles) - my macOS configuration, managed with GNU Stow. One bootstrap run installs the packages, links the configs and writes the macOS defaults.
- [homebrew-tap](https://github.com/pszypowicz/homebrew-tap) - the Homebrew tap that installs most of the tools above, plus my own builds of Ghostty, tmux, AeroSpace and SketchyBar.

### This site

- [hugo-theme-pager](https://github.com/pszypowicz/hugo-theme-pager) - the monospace-first theme that this blog uses. It fits the first page load into 14 KB.

## On AI-assisted posts

Some posts here are drafted by AI from my own notes, then edited and curated before publishing. Those posts are marked `ai-assisted` in their header.

## Disclaimer

All opinions on this site are my own. Any similarity with real people, situations, or companies is incidental. The content here does not represent the views or policies of my employers or clients.

All information on this site is published in good faith and for general information only. No warranties are made about completeness, reliability, or accuracy. Any action you take on the information you find here is strictly at your own risk, and I am not liable for any loss or damage connected with the use of this site.

## Contact

To contact me:

- [GitHub](https://github.com/pszypowicz)
- [LinkedIn](https://linkedin.com/in/pszypowicz)
- [howto.cloud](https://howto.cloud) - my cloud consulting business.
