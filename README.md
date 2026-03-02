# Doom emacs private module
My private doom.d Emacs config.

## Installation
```bash
git clone --depth 1 https://github.com/doomemacs/doomemacs ~/.emacs.d
git clone https://github.com/Oghma/emacs_doom.git ~/.doom.d
cd ~/.emacs.d
bin/doom install
bin/doom sync
```

## External dependencies
Run `bin/doom doctor` to verify your machine setup.

### Core packages
- libtool (vterm)
- cmake (vterm)

### Language tools
- `npx` and `prettier` (solidity formatting)
- `prettier-plugin-solidity` (global install recommended)
- `ruff` (python formatting)
- `pyright` (python language server)
- `rust-analyzer` (rust language server)
