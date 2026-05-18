local M = {}

---@class StatuslineConfig
---@field file StatuslineFileConfig
---@field path StatuslinePathConfig
---@field diagnostics StatuslineDiagnosticsConfig
---@field git StatuslineGitConfig
---@field mode_icons table<string, StatuslineModeIcon>

---@class StatuslineUserConfig
---@field file? StatuslineUserFileConfig
---@field path? StatuslineUserPathConfig
---@field diagnostics? StatuslineUserDiagnosticsConfig
---@field git? StatuslineUserGitConfig
---@field mode_icons? table<string, StatuslineModeIcon>

---@class StatuslinePathConfig
---@field max_length integer Maximum display width before path shortening is applied.
---@field strategy 'head_tail' Path shortening strategy.
---       `head_tail` keeps configured leading/trailing path segments around an ellipsis.
---@field head_segments integer Number of leading path segments to keep before the ellipsis.
---@field tail_segments integer Number of trailing path segments to keep after the ellipsis.
---@field fallback 'parent_file'|'filename' Fallback used when the shortened path is still longer than `max_length`.
---@field symbols StatuslinePathSymbols

---@class StatuslineUserPathConfig
---@field max_length? integer Maximum display width before path shortening is applied.
---@field strategy? 'head_tail' Path shortening strategy.
---@field head_segments? integer Number of leading path segments to keep before the ellipsis.
---@field tail_segments? integer Number of trailing path segments to keep after the ellipsis.
---@field fallback? 'parent_file'|'filename' Fallback used when the shortened path is still too long.
---@field symbols? StatuslineUserPathSymbols

---@class StatuslinePathSymbols
---@field modified string Symbol appended when the buffer is modified.
---@field readonly string Symbol appended when the buffer is readonly or not modifiable.
---@field unnamed string Symbol shown for unnamed buffers.
---@field newfile string Symbol appended when the buffer points to a new file.

---@class StatuslineUserPathSymbols
---@field modified? string Symbol appended when the buffer is modified.
---@field readonly? string Symbol appended when the buffer is readonly or not modifiable.
---@field unnamed? string Symbol shown for unnamed buffers.
---@field newfile? string Symbol appended when the buffer points to a new file.

---@class StatuslineFileConfig
---@field symbols table<string, string> Filetype icons keyed by `vim.bo.filetype`.
---       `*` is the fallback icon and `size` is the file-size block icon.

---@class StatuslineUserFileConfig
---@field symbols? table<string, string> Filetype icons keyed by `vim.bo.filetype`.

---@class StatuslineDiagnosticsConfig
---@field symbols StatuslineDiagnosticsSymbols

---@class StatuslineUserDiagnosticsConfig
---@field symbols? StatuslineUserDiagnosticsSymbols

---@class StatuslineDiagnosticsSymbols
---@field error string Symbol shown before error diagnostic count.
---@field warn string Symbol shown before warning diagnostic count.
---@field info string Symbol shown before info diagnostic count.
---@field hint string Symbol shown before hint diagnostic count.

---@class StatuslineUserDiagnosticsSymbols
---@field error? string Symbol shown before error diagnostic count.
---@field warn? string Symbol shown before warning diagnostic count.
---@field info? string Symbol shown before info diagnostic count.
---@field hint? string Symbol shown before hint diagnostic count.

---@class StatuslineGitConfig
---@field symbols StatuslineGitSymbols

---@class StatuslineUserGitConfig
---@field symbols? StatuslineUserGitSymbols

---@class StatuslineGitSymbols
---@field branch string Symbol shown before the current git branch.

---@class StatuslineUserGitSymbols
---@field branch? string Symbol shown before the current git branch.

---@class StatuslineModeIcon
---@field icon string Nerd Font icon shown for this mode.
---@field label string Text label shown for this mode.

---@type StatuslineConfig
local default_config = {
  path = {
    max_length = 45,
    strategy = 'head_tail',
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
      python = '',
      javascript = '',
      javascriptjsx = '',
      typescript = '',
      typescripttsx = '',
      javascriptreact = '',
      typescriptreact = '',
      html = '',
      htmldjango = '',
      htmlangular = '',
      css = '',
      scss = '',
      sass = '',
      less = '',
      json = '',
      jsonc = '',
      json5 = '',
      markdown = '',
      markdown_inline = '',
      mdx = '󰽛',
      vim = '',
      vimdoc = '',
      sh = '',
      bash = '',
      zsh = '',
      fish = '',
      rust = '',
      go = '',
      gomod = '',
      gosum = '',
      gotmpl = '󰟓',
      c = '',
      h = '',
      cpp = '',
      hpp = '',
      cmake = '',
      java = '',
      groovy = '',
      php = '',
      ruby = '',
      swift = '',
      kotlin = '',
      dart = '',
      elixir = '',
      erlang = '',
      haskell = '',
      ocaml = '',
      zig = '',
      scala = '',
      clojure = '',
      sql = '',
      mysql = '',
      plsql = '',
      sqlite = '',
      yaml = '',
      yml = '',
      toml = '',
      xml = '󰗀',
      dockerfile = '󰡨',
      dockercompose = '󰡨',
      terraform = '󱁢',
      hcl = '󱁢',
      gitcommit = '',
      gitconfig = '',
      gitignore = '',
      gitrebase = '',
      diff = '',
      properties = '',
      conf = '',
      dosini = '',
      dotenv = '',
      make = '',
      vue = '',
      svelte = '',
      astro = '',
      graphql = '',
      prisma = '',
      proto = '',
      nginx = '',
      apache = '',
      nix = '',
      helm = '󰠳',
      just = '',
      tex = '',
      typst = '',
      r = '󰟔',
      julia = '',
      powershell = '󰨊',
      ps1 = '󰨊',
    },
  },
  diagnostics = {
    symbols = {
      error = ' ',
      info = ' ',
      hint = ' ',
      warn = ' ',
    },
  },
  git = {
    symbols = {
      branch = '',
    },
  },
  mode_icons = {
    ['*'] = { icon = '', label = '' },
    n = { icon = ' ', label = 'NORMAL' },
    i = { icon = '', label = 'INSERT' },
    v = { icon = '󰈈', label = 'VISUAL' },
    V = { icon = '󰈈', label = 'V-LINE' },
    [''] = { icon = '󰈈', label = 'V-BLOCK' },
    c = { icon = '', label = 'COMMAND' },
    s = { icon = '󰒅', label = 'SELECT' },
    S = { icon = '󰒅', label = 'S-LINE' },
    [''] = { icon = '󰒅', label = 'S-BLOCK' },
    r = { icon = '󰛔', label = 'REPLACE' },
    R = { icon = '󰛔', label = 'REPLACE' },
    ['!'] = { icon = '', label = 'SHELL' },
    t = { icon = '', label = 'TERMINAL' },
  },
}

---@return StatuslineConfig
local function clone_defaults()
  return vim.deepcopy(default_config)
end

local schema = {
  path = {
    type = 'table',
    fields = {
      max_length = { type = 'integer', min = 1 },
      strategy = { type = 'string', values = { 'head_tail' } },
      head_segments = { type = 'integer', min = 0 },
      tail_segments = { type = 'integer', min = 0 },
      fallback = { type = 'string', values = { 'parent_file', 'filename' } },
      symbols = {
        type = 'table',
        fields = {
          modified = { type = 'string' },
          readonly = { type = 'string' },
          unnamed = { type = 'string' },
          newfile = { type = 'string' },
        },
      },
    },
  },
  file = {
    type = 'table',
    fields = {
      symbols = { type = 'string_map' },
    },
  },
  diagnostics = {
    type = 'table',
    fields = {
      symbols = {
        type = 'table',
        fields = {
          error = { type = 'string' },
          warn = { type = 'string' },
          info = { type = 'string' },
          hint = { type = 'string' },
        },
      },
    },
  },
  git = {
    type = 'table',
    fields = {
      symbols = {
        type = 'table',
        fields = {
          branch = { type = 'string' },
        },
      },
    },
  },
  mode_icons = {
    type = 'map',
    values = {
      type = 'table',
      fields = {
        icon = { type = 'string' },
        label = { type = 'string' },
      },
    },
  },
}

---@param value any
---@param name string
local function validate_table(value, name)
  if type(value) ~= 'table' then
    error(string.format('statusline: %s must be a table', name), 3)
  end
end

---@param value any
---@param name string
local function validate_string(value, name)
  if type(value) ~= 'string' then
    error(string.format('statusline: %s must be a string', name), 3)
  end
end

---@param value any
---@param name string
---@param min? integer
local function validate_integer(value, name, min)
  local qualifier = min == 1 and 'positive' or 'non-negative'

  if type(value) ~= 'number' or value ~= math.floor(value) then
    if min ~= nil then
      error(
        string.format('statusline: %s must be a %s integer', name, qualifier),
        3
      )
    end

    error(string.format('statusline: %s must be an integer', name), 3)
  end

  if min ~= nil and value < min then
    error(
      string.format('statusline: %s must be a %s integer', name, qualifier),
      3
    )
  end
end

---@param value string
---@param name string
---@param values string[]
local function validate_enum(value, name, values)
  for _, allowed in ipairs(values) do
    if value == allowed then
      return
    end
  end

  if #values == 1 then
    error(string.format('statusline: %s must be "%s"', name, values[1]), 3)
  end

  local quoted = {}
  for _, allowed in ipairs(values) do
    table.insert(quoted, string.format('"%s"', allowed))
  end
  error(
    string.format(
      'statusline: %s must be %s',
      name,
      table.concat(quoted, ' or ')
    ),
    3
  )
end

---@param value any
---@param rule table<string, any>
---@param name string
---@param partial boolean
local function validate_value(value, rule, name, partial)
  if rule.type == 'table' then
    validate_table(value, name)
    for key, child_value in pairs(value) do
      local child_rule = rule.fields[key]
      local child_name = name .. '.' .. key
      if child_rule == nil then
        error(string.format('statusline: unknown option %s', child_name), 3)
      end
      validate_value(child_value, child_rule, child_name, partial)
    end

    if not partial then
      for key, child_rule in pairs(rule.fields) do
        validate_value(value[key], child_rule, name .. '.' .. key, partial)
      end
    end
    return
  end

  if rule.type == 'map' then
    validate_table(value, name)
    for key, child_value in pairs(value) do
      validate_value(child_value, rule.values, name .. '.' .. key, partial)
    end
    return
  end

  if rule.type == 'string_map' then
    validate_table(value, name)
    for key, child_value in pairs(value) do
      validate_string(child_value, name .. '.' .. key)
    end
    return
  end

  if rule.type == 'string' then
    validate_string(value, name)
    if rule.values then
      validate_enum(value, name, rule.values)
    end
    return
  end

  if rule.type == 'integer' then
    validate_integer(value, name, rule.min)
  end
end

---@param config table<string, any>
---@param partial boolean
local function validate_config(config, partial)
  validate_table(config, partial and 'opts' or 'config')

  for key, value in pairs(config) do
    local rule = schema[key]
    if rule == nil then
      error(string.format('statusline: unknown option %s', key), 3)
    end
    validate_value(value, rule, key, partial)
  end

  if not partial then
    for key, rule in pairs(schema) do
      validate_value(config[key], rule, key, partial)
    end
  end

  return config
end

---@return StatuslineConfig
function M.defaults()
  return clone_defaults()
end

---@param opts? StatuslineUserConfig
---@return StatuslineConfig
function M.merge(opts)
  if opts ~= nil then
    validate_config(opts, true)
  end

  local merged = vim.tbl_deep_extend('force', clone_defaults(), opts or {})
  return validate_config(merged, false)
end

return M
