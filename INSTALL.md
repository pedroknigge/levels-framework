# levels-framework v1.2.0 — Installation

## Agent install prompt

Paste this into your coding agent:

```text
Install the levels-framework skill from https://github.com/pedroknigge/levels-framework.

Clone the repository, then run ./install.sh from the clone. The installer copies the skill into both native AGY roots (~/.gemini/config/skills/levels-framework and ~/.gemini/antigravity-cli/skills/levels-framework). When fx is on PATH or ~/.fx exists, it also copies a real directory (not a symlink) to ~/.fx/skills/levels-framework. Pass --fx to force that fx copy.

Do not symlink into ~/.fx/skills: fx does not follow symbolic links there.

After install:
- Antigravity: start a new AGY session and invoke /levels-framework
- Vercel fx: invoke $levels-framework
- Grok Build: invoke /levels-framework

Verify with ./tests/test_package.sh. For fx, run fx doctor skills (every skill file should load) and confirm /skills lists levels-framework. Uninstall with ./install.sh --uninstall.
```

## Install globally for Antigravity (`agy`)

Clone the repository and run the installer:

```bash
git clone https://github.com/pedroknigge/levels-framework.git
cd levels-framework
./install.sh
```

The installer writes the skill as a direct child of both native AGY roots:

```text
~/.gemini/config/skills/levels-framework/
~/.gemini/antigravity-cli/skills/levels-framework/
```

It never creates `~/.agy/skills`. Re-run `./install.sh` to update both copies.

### Uninstall

```bash
./install.sh --uninstall
```

This removes only the allowlisted `levels-framework` directories, including the fx copy when present.

## Install for Vercel fx

fx loads skills from `~/.fx/skills/<name>/SKILL.md`. It does not follow symbolic links in `~/.fx/skills/`, so this installer copies a real directory.

Install fx (stable), then install the skill:

```bash
curl -fsSL https://fx.sh/setup.sh | bash
export PATH="$HOME/.local/bin:$PATH"
git clone https://github.com/pedroknigge/levels-framework.git
cd levels-framework
./install.sh
```

`./install.sh` copies to `~/.fx/skills/levels-framework` when `fx` is on `PATH` or `~/.fx` already exists. To install the fx copy even when fx is not detected:

```bash
./install.sh --fx
```

Invoke the skill with `$levels-framework`:

```text
$levels-framework Decide the target level for a disposable personal script.
```

Or from a shell:

```bash
fx ask '$levels-framework Decide the target level for a disposable personal script.'
```

### Uninstall

```bash
./install.sh --uninstall
```

## Install in Grok Build CLI

### Global install

```bash
mkdir -p ~/.grok/skills
cp -R levels-framework ~/.grok/skills/
```

### Project-local install

```bash
mkdir -p .grok/skills
cp -R levels-framework .grok/skills/
```

## Verify

Run the reproducible package and installer checks:

```bash
./tests/test_package.sh
```

After a global install, verify both AGY copies:

```bash
test -f ~/.gemini/config/skills/levels-framework/SKILL.md
test -f ~/.gemini/antigravity-cli/skills/levels-framework/SKILL.md
test ! -e ~/.agy/skills/levels-framework
cmp SKILL.md ~/.gemini/config/skills/levels-framework/SKILL.md
cmp SKILL.md ~/.gemini/antigravity-cli/skills/levels-framework/SKILL.md
```

When fx was detected or `--fx` was used, also verify the real fx copy:

```bash
test -d ~/.fx/skills/levels-framework
test ! -L ~/.fx/skills/levels-framework
test -f ~/.fx/skills/levels-framework/SKILL.md
cmp SKILL.md ~/.fx/skills/levels-framework/SKILL.md
fx doctor skills
```

`fx doctor skills` reports whether skill files load. Inside fx, `/skills` should list `levels-framework` from the global fx root.

Start a new AGY session and invoke the skill explicitly:

```bash
agy --mode plan --output-format json -p "/levels-framework Decide the target level for a disposable personal script."
```

The response should include `TARGET LEVEL`, `Justification`, `Non-goals`,
`Assumptions`, and `Re-evaluate if`. AGY flags must precede `-p`.

For fx, run `fx doctor skills` and confirm every skill file loads. Open
`/skills` and you should see `levels-framework`. Invoke it with
`$levels-framework`.

For Grok, run `grok inspect` or type `/skills` inside the TUI. You should see
`levels-framework`.

## Usage examples

Use any of these in a prompt:

- Apply the LEVELS framework
- Decide the target level for this change
- What level is this code?
- framework de niveles
- nivel de solución / nivel objetivo
- assess code level / LEVELS decision

In fx, invoke the skill as `$levels-framework`.

## Contents

```text
levels-framework/
├── INSTALL.md
├── SKILL.md
├── VERSION
├── install.sh
├── references/
│   ├── examples-and-antipatterns.md
│   └── scoring-details.md
└── tests/
    └── test_package.sh
```
