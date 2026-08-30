# levels-framework v1.2.0 — Installation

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

This removes only the two `levels-framework` directories listed above.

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

Start a new AGY session and invoke the skill explicitly:

```bash
agy --mode plan --output-format json -p "/levels-framework Decide the target level for a disposable personal script."
```

The response should include `TARGET LEVEL`, `Justification`, `Non-goals`,
`Assumptions`, and `Re-evaluate if`. AGY flags must precede `-p`.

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
