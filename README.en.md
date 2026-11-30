# tutorIA

*[Versión en español](README.md)*

Tools for using AI **without letting it think for you**.

It's easy to have AI solve the assignment, feel like you understood, and learn nothing. tutorIA changes how Claude (and other chat apps) respond so that you do the thinking: hints instead of answers, checks that don't spoil the exercise, and deliberate friction in the courses you actually want to learn. AI is a tool, and you need to know how to do the work to use it well.

## What's in it

| Tool | What it's for | Where it works |
|---|---|---|
| **Tutor** | Teaches with questions and hints. Never writes the code or the answer for your actual task. On a new topic it gives verified sources (Wikipedia + a classic of the field). At the end you write your own notes, and the next session opens with a quiz on them. | Claude Code, Claude.ai, ChatGPT, Gemini |
| **check** | A referee for code you wrote yourself. You pick a level and it says no more: 0 verdict (works / doesn't), 1 location, 2 hint, 3 explanation, 4 fix. It only goes up when you ask. | Claude Code, Claude.ai, ChatGPT, Gemini |
| **Ship** | For real projects. You write the core; Claude writes the commodity parts, but only after you show you understand them. Friction depends on how close the deadline in `CORE.md` is, and every question you skip is logged in `DEBT.md`. | Claude Code only |
| **Learning mode** | Turned on per course with one line in its `CLAUDE.md`. There, Claude teaches instead of doing, even if you say "just do it". A hook stops Claude from removing that line: only you can. | Claude Code only |

**Which one?** Want to understand a topic or work through a school task? **Tutor**. Already wrote it and want to know if it's right without having it solved for you? **check**. Building something real, with a deadline? **Ship**. Want a whole course to be "no shortcuts"? **Learning mode**.

## Claude Code

You need [Claude Code](https://code.claude.com/docs), `git`, `bash` and `jq`.

```bash
git clone https://github.com/hownioni/tutor-ia.git
cd tutor-ia
./install.sh
```

`jq`: Arch `sudo pacman -S jq` · Debian/Ubuntu `sudo apt install jq` · macOS `brew install jq` · Windows `winget install jqlang.jq`.

The installer copies the files into `~/.claude/` and adds the hook to `~/.claude/settings.json` without touching anything else. Before replacing a file of yours it saves a `.bak` copy. It's safe to run more than once.

**Use:**

- **Tutor or Ship:** type `/config` and pick the *Output style*. It applies from your next message.
- **check:** `/check 0 file.c`, `/check 2 src/`, etc. No level means 0. Say "next" or "level 2" to go up.
- **Learning mode:** in the `CLAUDE.md` of the course folder, add:
  ```
  @~/.claude/learning-mode.md
  ```
  If you want to choose "tutor, or just do it?" each time, also add `learning-override: allowed`. Without that line, "just do it" only tells you which file and line to look at.

**Update:** `git pull && ./install.sh`. Files you didn't change are replaced silently; files you changed are saved as `.bak` first.

**Uninstall:** `./install.sh --uninstall`. Removes the files (except ones you changed) and the hook.

### Windows

Works through **Git Bash** ([Git for Windows](https://git-scm.com/downloads/win)), which Claude Code already uses for hooks. Install `jq` with `winget install jqlang.jq`, open Git Bash and follow the steps above. **Not tested on Windows yet**: if you try it, tell us how it went in an issue.

## Chat apps (Claude.ai, ChatGPT, Gemini)

Tutor and check also come as *skills* for chat apps, in Spanish and English. Download the `.zip` you want:

| | Español | English |
|---|---|---|
| Tutor | [es-tutor.zip](https://github.com/hownioni/tutor-ia/raw/main/dist/es-tutor.zip) | [en-tutor.zip](https://github.com/hownioni/tutor-ia/raw/main/dist/en-tutor.zip) |
| check | [es-check.zip](https://github.com/hownioni/tutor-ia/raw/main/dist/es-check.zip) | [en-check.zip](https://github.com/hownioni/tutor-ia/raw/main/dist/en-check.zip) |

Or copy the text directly: [chat/es/](chat/es/) · [chat/en/](chat/en/).

**Claude.ai** (all plans, Free included):
1. Turn on *Code execution and file creation* in Settings → Capabilities. Skills need it.
2. Upload the `.zip` in Customize → Skills and turn it on.
3. A skill kicks in when Claude sees it applies. For Tutor to be on **all the time**, create a Project instead and paste the text of `SKILL.md` (without the block between `---` at the top) into the project instructions.

**ChatGPT:** personal plans (Free, Go, Plus, Pro) can't upload skills; that's Business, Enterprise and Edu only. Create a **Project**, open ••• → Project settings, and paste the text of `SKILL.md` (without the block between `---`) into *Instructions*. Works on Free. The general custom instructions are too short on Free and Go (1,500 characters).

**Gemini:** Customize → Skills → Create. Either upload the folder (web and Mac app) or pick *Create manually* and paste the name, description and instructions. Use it by typing `/tutor` or `/check`, or let Gemini apply it on its own. (Gems go away on December 17, 2026; skills replace them.)

**Notes in chat apps:** the chat doesn't keep files for you. At the end of a Tutor session you write your summary and it hands it back with a date for you to paste into your notes. Next time, paste your notes at the start and it opens with a quiz.

## Limits (honestly)

- **In chat apps it's all on you.** Nothing stops you from opening another chat and asking for the answer. tutorIA moves the temptation out of the way; it doesn't forbid it.
- **The Claude Code hook is a heuristic.** It blocks the obvious attempts to edit your learning-mode lines or your deadline, not every possible one.
- The instructions Claude reads are in English on purpose (it follows them just as well, and there's only one version to maintain). Claude replies in your language.

## License

[MIT](LICENSE)
