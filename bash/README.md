# Bash configuration

Run `./bash/setup.sh` from the dotfiles repository on Linux or illumos. It
backs up an existing `~/.bashrc` and links it to `bash/bashrc`. Future edits
then take effect from the repository on that machine.

The shared configuration discovers installed Bash completion frameworks,
loads Cargo and NVM when available, and handles illumos tool paths. Git's
completion script must also be installed; both current machines provide it
through their system packages.

Keep private or machine-specific overrides in `~/.bashrc.local`, which is
loaded last. This file is not managed or overwritten by setup. For example,
a host can set its SSH-agent socket or libvirt connection there.

Bash login sessions must also load `~/.bashrc`. Both current machines already
have this in `~/.profile`. If you add `~/.bash_profile` or `~/.bash_login`,
make sure the selected login file sources `~/.bashrc` too. Existing login
files and their host-specific settings are preserved by setup.

After changing the configuration, open a new terminal or run
`source ~/.bashrc`. Repository changes need to be synced to each machine;
symlinks do not synchronize Git checkouts across hosts.
