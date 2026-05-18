<!-- @format -->

<div align="center">

# statusline.nvim

### A focused Neovim statusline with built-in editor context blocks.

`statusline.nvim` installs an active statusline that shows the current mode, file
context, diagnostics, git branch, marks, search state, selections, and prose word
counts while keeping inactive windows compact.

It is intentionally small and opinionated: call `setup()` and get a complete
statusline without composing sections or installing icon/statusline dependencies.

![Statusline preview](./assets/statusline-preview.png)

</div>

---

## Features

- Active and inactive statusline layouts
- Configurable mode icons and labels
- Filetype icons with a fallback symbol
- Shortened file paths with modified, readonly, unnamed, and new-file states
- Diagnostic counts ordered by severity
- File size display
- Git branch display with cached lookups
- Global `M` mark location display
- Search progress and no-match display
- Visual selection line and character counts
- Word counts for Markdown and AsciiDoc buffers
- Lazy-friendly `setup()` entrypoint

## Requirements

- Neovim 0.10+
- A Nerd Font is recommended for the default icons

## Installation

### lazy.nvim

```lua
{
  'gabrielgnsilva/statusline.nvim',
  opts = {}, -- required for lazy.nvim to call setup()
}
```

In lazy.nvim, `opts = {}` makes lazy call `require('statusline').setup({})`
automatically. Without `opts` or a custom `config`, the plugin can still load,
but `setup()` is not called.

## Usage

Configure it directly:

```lua
require('statusline').setup({})
```

Or override only the options you want to customize:

```lua
require('statusline').setup({
  path = {
    max_length = 60,
    head_segments = 1,
    tail_segments = 2,
    fallback = 'parent_file',
    symbols = {
      modified = '[M]',
      readonly = '[R]',
      unnamed = '󰈔',
      newfile = '󰝒',
    },
  },
  file = {
    symbols = {
      ['*'] = '',
      size = '󰈔',
      lua = '',
      markdown = '',
    },
  },
  diagnostics = {
    symbols = {
      error = ' ',
      warn = ' ',
      info = ' ',
      hint = ' ',
    },
  },
  git = {
    symbols = {
      branch = '',
    },
  },
  mode_icons = {
    n = { icon = ' ', label = 'NORMAL' },
    i = { icon = '', label = 'INSERT' },
  },
})
```

### Configuration reference

- `path.max_length`: maximum display width before path shortening is applied
- `path.strategy`: path shortening strategy; currently supports `head_tail`
- `path.head_segments`: leading path segments kept before the ellipsis
- `path.tail_segments`: trailing path segments kept after the ellipsis
- `path.fallback`: fallback when the shortened path is still too long;
  supports `parent_file` or `filename`
- `path.symbols`: symbols for `modified`, `readonly`, `unnamed`, and `newfile`
- `file.symbols`: filetype icons keyed by `vim.bo.filetype`; `*` is the
  fallback icon and `size` is used by the file-size block
- `diagnostics.symbols`: symbols for `error`, `warn`, `info`, and `hint` counts
- `git.symbols.branch`: symbol shown before the current git branch
- `mode_icons`: mode metadata keyed by Neovim mode, each with `icon` and `label`

## Built-in blocks

The default active statusline is arranged as:

```text
[mode] | [file_type] [file_path] | [diagnostics] | [file_size]    [git_branch] | [mark_m] | [search_count] | [selection_count] | [word_count] line:col percent
```

| Block             | Example                  | Description                                                                         |
| ----------------- | ------------------------ | ----------------------------------------------------------------------------------- |
| `mode`            | ` NORMAL`               | Current editor mode using `mode_icons`.                                             |
| `file_type`       | ``                      | Filetype icon from `file.symbols`, falling back to `file.symbols['*']`.             |
| `file_path`       | `lua/.../config.lua [M]` | Relative path with shortening plus modified, readonly, unnamed, or new-file state.  |
| `diagnostics`     | ` 1  2`                | Current-buffer diagnostic counts ordered by error, warning, info, then hint.        |
| `file_size`       | `󰈔 1.5 KB`               | Current file size, hidden for missing/new files.                                    |
| `git_branch`      | ` main`                 | Current Git branch, cached briefly to avoid repeated shell lookups while rendering. |
| `mark_m`          | `[@] notes.md:42`        | Location of the global `M` mark when set.                                           |
| `search_count`    | `/term [1/3]`            | Current search progress or no-match state for recent searches.                      |
| `selection_count` | `3L 17C`                 | Selected line and character counts in visual modes.                                 |
| `word_count`      | `120 words`              | Word count for Markdown and AsciiDoc buffers.                                       |

Inactive windows use a compact layout with the file path, file state flags,
filetype icon, cursor location, and progress percentage.

## Notes

- Git branch detection requires the `git` executable. Branch names are cached by
  repository root for a few seconds to avoid repeated lookups while rendering the
  statusline.
- The default symbols are Nerd Font glyphs. Override `path.symbols`,
  `file.symbols`, `diagnostics.symbols`, `git.symbols`, or `mode_icons` if your
  font does not include them.

## Plugin structure

- `lua/statusline.lua` exposes `setup()` and the active configuration
- `lua/statusline/config.lua` owns defaults, option merging, and validation
- `lua/statusline/statusline.lua` installs the statusline layouts and highlights
- `lua/statusline/blocks.lua` loads and renders statusline blocks
- `lua/statusline/blocks/*.lua` contains the built-in block implementations
- `tests/statusline/` contains Plenary specs

## Testing

From the plugin directory:

```bash
git clone --depth 1 https://github.com/nvim-lua/plenary.nvim /tmp/plenary.nvim
make test
```

Or point the test runner at an existing Plenary checkout:

```bash
PLENARY_DIR=/path/to/plenary.nvim make test
```

## Release process

See [RELEASE.md](./RELEASE.md) for the release checklist and tag strategy.

## License

MIT. See [LICENSE](./LICENSE).
