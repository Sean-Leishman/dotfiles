# Neovim

The config is a git submodule, [Sean-Leishman/nvim](https://github.com/Sean-Leishman/nvim), at `nvim/.config/nvim/`.
Edit it there, commit and push in the submodule, then commit the new pointer here.

Plugins are managed by lazy.nvim, one file each in `lua/leishman/plugins/`, pinned in `lazy-lock.json`. They install on
first launch. `:Lazy` manages them, and `:Mason` manages language servers. The leader key is `Space`.

## Finding things

| Key | Action |
|-----|--------|
| `<leader>ff` | Find files |
| `<leader>gf` | Find git-tracked files |
| `<leader>pv` | Find files in the current file's folder |
| `<leader>fp` | Search the project as you type |
| `<leader>ps` | Search the project for a word you enter |
| `<leader>fn` | Reopen the last search |
| `<leader><leader>` | Switch between the last two buffers |
| `:UndotreeToggle` | Undo tree |

Harpoon keeps a short list of files to jump between: `<leader>a` adds the current one, `<C-h>` `<C-t>` `<C-n>` `<C-s>`
open files 1 to 4, and `<C-e>` shows the list.

Spectre finds and replaces across files: `<leader>R` opens it, `<leader>rw` uses the word under the cursor,
`<leader>rp` stays in the current file.

## Code

| Key | Action |
|-----|--------|
| `gd` / `gD` | Definition / declaration |
| `gi` / `go` | Implementation / type definition |
| `grr` | References (built into Neovim) |
| `K` / `gs` | Documentation / signature help |
| `<F2>` / `<F3>` / `<F4>` | Rename / format / code action |
| `gl`, `[d`, `]d` | Show, previous and next diagnostic |
| `<leader>xx` / `<leader>xX` | All diagnostics / this buffer's |

Completion: `Tab` or `<C-j>` for the next item, `Shift-Tab` or `<C-k>` for the previous, `Enter` accepts, `<C-e>` cancels
and `<C-Space>` opens the menu.

Debugging: `<F5>` starts or continues, `<F10>` steps over, `<F11>` into, `<F12>` out, and `<leader>db` toggles a breakpoint.

## Git and jj

| Key | Action |
|-----|--------|
| `<leader>gs` | Git status (fugitive) |
| `]c` / `[c` | Next / previous change |
| `<leader>hs` / `<leader>hr` | Stage / reset the change |
| `<leader>hp` / `<leader>hb` | Preview the change / blame the line |
| `<leader>jl` / `<leader>js` | jj log / status |
| `<leader>jd` / `<leader>je` | jj describe / edit |

## Changed from the defaults

| Key | Action |
|-----|--------|
| `9` / `0` | Start / end of line (usually `0` and `$`) |
| `s`, `ss`, `S` | Replace a motion, the line, or to the end of the line with the last yank |
| `Y` | Yank to the end of the line |
| `gV` | Select what was last changed or pasted |
| `<C-c>` | Copy to the system clipboard |
| `J` / `K` in visual mode | Move the selected lines down / up |
| `<leader><CR>` | Clear search highlighting |

Surround: `cs"'` changes `"` to `'`, `ds'` deletes `'`, `ysiw]` surrounds a word with `[]`, `yss"` surrounds the line.

## Vim reminders

| Keys | Action |
|------|--------|
| `w` `b` `e` | Next word, previous word, end of word |
| `gg` `G` `{` `}` | File start, file end, previous and next paragraph |
| `<C-d>` `<C-u>` | Half a page down, up |
| `v` `V` `<C-v>` | Select characters, lines, a block |
| `ci{` `ca(` `di"` `da'` | Change or delete inside or around a pair |
| `yt{` `dt'` | Yank or delete up to a character |
| `*` `#` | Search for the word under the cursor, forward or back |
| `u` `<C-r>` | Undo, redo |

```vim
:%s/old/new/gc          " replace in the file, asking each time
:10,20s/old/new/g       " replace in lines 10 to 20
:r !{command}           " insert a command's output
```

Help: `:help x` for normal mode, and `v_`, `i_`, `:` or `'` before the name for visual mode, insert mode, commands and options.
