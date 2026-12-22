# Public Copilot skills in WSL

## Symptom and root cause

Windows installs public skills, but WSL has a separate Copilot skill directory.
A skill available in Windows is not automatically available in WSL.

## Fix

`setup-windows.ps1` installs the public skills from `copilot/skills` into
the Windows Copilot skill directory. It also links those skills into the
default WSL distribution when WSL is available. Existing WSL skill paths
are preserved; the setup reports a conflict instead of replacing them.

To install manually in WSL, run this command from the public checkout:

```bash
bash copilot/install-skills-wsl.sh
```

The default target is `~/.copilot/skills`. The installer links to the
checkout's public skills, so keep that checkout available. For a separate
Windows installation, pass `--source <installed-public-skills>` and
`--names-from <public-checkout-skills>` to select only public skills.
Use `--target <directory>` to select a separate target for validation.

## Prevention

Keep public skills under `copilot/skills`. The Windows setup discovers each
skill directory; the WSL installer selects only those public names.
It refuses to replace an existing directory or a different skill link.
Run the installer again after adding a skill or fixing a reported conflict.

Run `/pr-finish` explicitly to simplify, publish, and own a PR through merge.
Use `/pr-finish <PR reference>` to select a different PR.
