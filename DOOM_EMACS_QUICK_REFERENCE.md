# Doom Emacs Quick Reference

Key notation: `C-` means Control, `M-` means Meta/Alt, and `SPC` means Space.
These notes assume Doom's Evil (Vim) mode.

## Files, buffers, and windows

- Save the current file: `:w` or `C-x C-s`.
- Switch buffers: `SPC b b`, then choose a buffer.
- Move between windows: `C-w j` (down) or `C-w k` (up).
- Close the current Dired window: `q`.

## Dired file management

- Open a directory: `C-x d`, enter a path, then press Enter.
- Mark a file: move to its row and press `m`.
- Rename marked file(s): press `R`, enter the destination name, then press Enter.
- The `*` beside a filename indicates that it is marked.

## Compilation

- Start a compilation: `M-x compile`, then enter a command such as `make`.
- In the `*compilation*` window, press `RET` on an error to visit its source location.
- Move between the code and compilation windows: `C-w j` / `C-w k`.
- Visit next/previous errors: `M-g n` / `M-g p`.

## Evaluating Emacs Lisp

- In `*scratch*`, put point after an expression and run `M-x eval-print-last-sexp`
  to insert its result into the buffer.
- `C-x C-e` evaluates the expression before point and displays the result in
  the echo area.
- Evaluate the whole buffer: `M-x eval-buffer`.
- In Doom, `SPC :` opens the extended-command prompt.

## Reloading Doom configuration

- Reload the current configuration: `M-x doom/reload`.
- After changing `init.el` or enabled modules, run `doom sync` in a terminal
  and restart Emacs.
- Refresh font settings: `M-x doom/reload-font`.

