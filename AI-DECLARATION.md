---
version: "0.1.2"
level: copilot
processes:
  design: pair
  implementation: copilot
  documentation: copilot
  testing: copilot
  review: none
  deployment: assist
---

This format is based on [AI-DECLARATION.md](https://ai-declaration.md/en/0.1.2).

## Notes

This declaration covers the changes made in this fork since December 2026. The code inherited from [sidhant947/water-sort](https://github.com/sidhant947/water-sort) is covered by [the original author's declaration](https://github.com/sidhant947/water-sort/blob/3b9022afbaa6131b6193d43a88b048e26e474568/AI-DECLARATION.md), linked here as it was when this fork began.

Unlike the original project, this fork actively uses online AI tools:

- **[Claude Code](https://claude.com/claude-code)** — most of the implementation, tests and documentation.
- **Gemini** — design mockups, and some simple coding tasks through Gemini in Android Studio.

### What AI is used for

- Design - pair: The maintainer sets the direction and makes the decisions. Gemini helps with mockups, and Claude Code works out the details.
- Implementation - copilot: Claude Code writes most of the code from issues and decisions made by the maintainer. Gemini in Android Studio is used for some simple tasks.
- Testing - copilot: Claude Code writes the automated tests and checks changes on a test phone. The maintainer also plays the game and confirms the result.
- Documentation - copilot: Claude Code drafts the documentation, issues and pull requests. The maintainer reviews them.
- Review - none: The maintainer decides what gets merged.
- Deployment - assist: Claude Code wrote the build and CI workflows. The maintainer decides when to release and publishes it.
