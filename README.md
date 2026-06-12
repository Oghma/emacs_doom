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

## Theme

The config uses the N Λ N O look via
[doom-nano-themes](https://github.com/ronisbr/doom-nano-themes) (vendored in
`themes/`) and
[doom-nano-modeline](https://github.com/ronisbr/doom-nano-modeline).

The default theme is `doom-nano-dark`; switch to the light variant by setting
`doom-theme` to `doom-nano-light` in `+ui.el`.

After pulling these changes run `doom sync` and restart Emacs. The fonts used
by N Λ N O must be installed on the system:

```
brew install --cask font-roboto-mono font-roboto-slab
```

## External packages
Run `bin/doom doctor` to see missing packages.

### Core packages
- libtool (vterm)
- cmake (vterm)

### Language tools
- `npx` and `prettier` (solidity formatting)
- `prettier-plugin-solidity` (global install recommended)
- `ruff` (python formatting)
- `pyright` (python language server)
- `rust-analyzer` (rust language server)
