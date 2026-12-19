vim.g.mapleader = ' '
vim.g.maplocalleader = ' '
vim.g.have_nerd_font = false

vim.o.number = true
vim.o.relativenumber = true

vim.o.mouse = 'a'

vim.o.showmode = false

vim.o.breakindent = true

vim.o.undofile = true

vim.o.ignorecase = true
vim.o.smartcase = true

vim.o.signcolumn = 'yes'

vim.o.updatetime = 250
vim.o.timeoutlen = 300

vim.o.splitright = true
vim.o.splitbelow = false

vim.o.list = true
--vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }
vim.opt.listchars = { tab = '  ', trail = '·', nbsp = '␣' }
vim.opt.tabstop = 4

vim.o.inccommand = 'split'

vim.o.cursorline = true

vim.o.scrolloff = 0

vim.o.confirm = true

-- nvim clears multicursors with <C-l> by default, but that is mapped to window navigation below
vim.keymap.set('n', '<Esc>', function()
  vim.cmd.nohlsearch()
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace 'nvim.multicursor', 0, -1)
end, { desc = 'Clear search highlight and multicursors' })

vim.keymap.set('t', '<Esc><Esc>', '<C-\\><C-n>', { desc = 'Exit terminal mode' })

vim.keymap.set('n', '<C-h>', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<C-l>', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<C-j>', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<C-k>', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

local goto_next_diagnostic = function()
  vim.diagnostic.jump { count = 1 }
end
local goto_prev_diagnostic = function()
  vim.diagnostic.jump { count = -1 }
end

vim.keymap.set('n', '<leader>qq', ':cclose<CR>', { desc = 'Close [Q]uickfix list' })
vim.keymap.set('n', '<leader>qo', ':copen<CR>', { desc = 'Open [Q]uickfix list' })
vim.keymap.set('n', '<leader>qd', vim.diagnostic.setqflist, { desc = 'Populate [Q]uickfix list with [D]iagnostics' })
vim.keymap.set('n', '<M-n>', ':cnext<CR>', { desc = 'Go to next [Q]uickfix' })
vim.keymap.set('n', '<M-p>', ':cprev<CR>', { desc = 'Go to prev [Q]uickfix' })

vim.keymap.set('n', '<leader>do', vim.diagnostic.open_float, { desc = '[D]iagnostic [O]pen in floating window' })
vim.keymap.set('n', '<leader>dn', goto_next_diagnostic, { desc = 'Go [D]iagnostic [N]ext' })
vim.keymap.set('n', '<leader>dp', goto_prev_diagnostic, { desc = 'Go [D]iagnostic [P]prev' })

vim.keymap.set('n', '<C-Right>', '<C-w>>', { desc = 'Increase width of window' })
vim.keymap.set('n', '<C-Left>', '<C-w><', { desc = 'Decrease width of window' })
vim.keymap.set('n', '<C-Up>', '<C-w>+', { desc = 'Increase height of window' })
vim.keymap.set('n', '<C-Down>', '<C-w>-', { desc = 'Decrease height of window' })

vim.keymap.set('n', '<leader>y', '"+y', { desc = 'Yank to system clipboard' })
vim.keymap.set('v', '<leader>y', '"+y', { desc = 'Yank to system clipboard' })
vim.keymap.set('n', '<leader>p', '"+p', { desc = 'Paste from system clipboard' })
vim.keymap.set('v', '<leader>p', '"+p', { desc = 'Paste from system clipboard' })

vim.keymap.set('n', '<leader>Yr', function()
  vim.fn.setreg('*', vim.fn.expand '%')
end, { desc = 'Yank relative file name to system clipboard' })
vim.keymap.set('n', '<leader>Yf', function()
  vim.fn.setreg('*', vim.fn.expand '%:p')
end, { desc = 'Yank full file name to system clipboard' })
vim.keymap.set('n', '<leader>Yp', function()
  vim.fn.setreg('*', vim.fn.expand '%:p:h')
end, { desc = 'Yank full path of current file to system clipboard' })

vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('kickstart-highlight-yank', { clear = true }),
  callback = function()
    vim.hl.hl_op()
  end,
})

vim.api.nvim_create_autocmd('FocusGained', {
  desc = 'Update file when there are changes',
  group = vim.api.nvim_create_augroup('roju-focus-checktime', { clear = true }),
  callback = function()
    vim.cmd 'checktime'
  end,
})

-- `sudo nvim` keeps $HOME on macOS, so root would write into my nvim cache/data
-- folders and leave root-owned files behind. Run a bare nvim instead.
-- We skip anything below this e.g. all plugins and such, everything above should be fine
if vim.uv.getuid() == 0 then
  vim.o.shadafile = 'NONE'
  vim.o.swapfile = false
  vim.o.undofile = false
  return
end

-- needs to happen after the sudo check above
-- with this enabled nvim can write root-owned files into ~/.cache/nvim/luac
vim.loader.enable()

---
--- VIM PACK
---
do
  local hooks = function(ev)
    ---@type vim.event.packchanged.data
    local data = ev.data
    local name, kind = data.spec.name, data.kind

    ---@param cmd string[]
    local maybe_exec = function(cmd)
      if vim.fn.executable(cmd[1]) == 1 then
        vim.system(cmd, { cwd = data.path })
      end
    end

    if name == 'LuaSnip' and (kind == 'install' or kind == 'update') then
      maybe_exec { 'make', 'install_jsregexp' }
    end
    if name == 'fff' and (kind == 'install' or kind == 'update') then
      if not ev.data.active then
        vim.cmd.packadd 'fff'
      end
      require('fff.download').download_or_build_binary()
    end
    -- Parsers have to match the queries shipped with the plugin
    if name == 'nvim-treesitter' and kind == 'update' then
      if not ev.data.active then
        vim.cmd.packadd 'nvim-treesitter'
      end
      -- Same as :TSUpdate, but that compiles up to 100 parsers at once
      require('nvim-treesitter').update(nil, { summary = true, max_jobs = 4 })
    end
  end
  vim.api.nvim_create_autocmd('PackChanged', { callback = hooks })
end

vim.api.nvim_create_user_command('PackRemoveNonActive', function()
  local non_active_packages = vim
    .iter(vim.pack.get())
    :filter(function(x)
      return not x.active
    end)
    :map(function(x)
      return x.spec.name
    end)
    :totable()
  vim.pack.del(non_active_packages)
  print('Removed ' .. #non_active_packages .. ' packages')
end, { desc = 'Remove non active vim.pack packages' })

---Helper for github repos
---@param repo string
---@return string
local function gh(repo)
  return 'https://github.com/' .. repo
end

vim.pack.add {
  { name = 'rose-pine', src = gh 'rose-pine/neovim' },
  gh 'nvim-lua/plenary.nvim',
  gh 'nvim-tree/nvim-web-devicons',
  gh 'MunifTanjim/nui.nvim',
  gh 'NMAC427/guess-indent.nvim',
  gh 'nvim-lualine/lualine.nvim',
  gh 'folke/todo-comments.nvim',
  gh 'echasnovski/mini.nvim',
  gh 'echasnovski/mini.icons',
  gh 'kylechui/nvim-surround',
  gh 'tpope/vim-fugitive',
  gh 'sindrets/diffview.nvim',
  gh 'lewis6991/gitsigns.nvim',
  gh 'stevearc/oil.nvim',
  { src = gh 'nvim-neo-tree/neo-tree.nvim', version = vim.version.range '3' },
  gh 'folke/which-key.nvim',
  gh 'dmtrKovalenko/fff',
  gh 'stevearc/conform.nvim',
  gh 'L3MON4D3/LuaSnip',
  gh 'folke/lazydev.nvim',
  { src = gh 'saghen/blink.cmp', version = 'v1' },
  gh 'nvim-treesitter/nvim-treesitter',
  gh 'j-hui/fidget.nvim',
  gh 'neovim/nvim-lspconfig',
  gh 'mason-org/mason.nvim',
  gh 'mason-org/mason-lspconfig.nvim',
  gh 'WhoIsSethDaniel/mason-tool-installer.nvim',
}

---
--- THEME
---
require('rose-pine').setup {}
vim.cmd 'colorscheme rose-pine'

---
--- GUESS INDENT
---
require('guess-indent').setup {
  auto_cmd = true,
  override_editorconfig = false,
  filetype_exclude = {
    'netrw',
    'tutor',
  },
  buftype_exclude = {
    'help',
    'nofile',
    'terminal',
    'prompt',
  },
  on_tab_options = {
    ['expandtab'] = false,
    ['tabstop'] = 4,
    ['softtabstop'] = 4,
    ['shiftwidth'] = 4,
  },
  on_space_options = {
    ['expandtab'] = true,
    ['tabstop'] = 'detected',
    ['softtabstop'] = 'detected',
    ['shiftwidth'] = 'detected',
  },
}

---
--- STATUSLINE
---
require('lualine').setup {
  sections = {
    lualine_a = { 'mode' },
    lualine_b = { 'branch', 'diff', 'diagnostics' },
    lualine_c = { { 'filename', path = 1 } },
    lualine_x = { 'encoding', 'fileformat', 'filetype' },
    lualine_y = { 'progress' },
    lualine_z = { 'location' },
  },
  inactive_sections = {
    lualine_a = {},
    lualine_b = {},
    lualine_c = { { 'filename', path = 1 } },
    lualine_x = { 'location' },
    lualine_y = {},
    lualine_z = {},
  },
}

---
--- TODO COMMENTS
---
require('todo-comments').setup {
  signs = false,
}

---
--- MINI
---
require('mini.ai').setup { n_lines = 500 }
require('mini.surround').setup()
local statusline = require 'mini.statusline'
statusline.setup { use_icons = vim.g.have_nerd_font }
---@diagnostic disable-next-line: duplicate-set-field
statusline.section_location = function()
  return '%2l:%-2v'
end

---
--- DIFF VIEW
---
require('diffview').setup {}

---
--- GIT SIGNS
---
do
  local gitsigns = require 'gitsigns'
  gitsigns.setup {
    signs = {
      add = { text = '+' },
      change = { text = '~' },
      delete = { text = '_' },
      topdelete = { text = '‾' },
      changedelete = { text = '~' },
    },
  }
  local next_hunk = function()
    gitsigns.nav_hunk 'next'
  end
  local prev_hunk = function()
    gitsigns.nav_hunk 'prev'
  end
  vim.keymap.set('n', ']g', next_hunk, { desc = 'Goto next git hunk' })
  vim.keymap.set('n', '[g', prev_hunk, { desc = 'Goto prevgit hunk' })
  vim.keymap.set('n', '<leader>bl', gitsigns.blame_line, { desc = 'Git [B]lame [L]line}' })
  vim.keymap.set('n', '<leader>bb', gitsigns.blame, { desc = 'Git [B]lame Buffer' })
  vim.keymap.set('n', '<leader>hp', gitsigns.preview_hunk, { desc = 'Git [H]unk [P]review}' })
  vim.keymap.set('n', '<leader>hi', gitsigns.preview_hunk_inline, { desc = 'Git [H]unk [I]inline Preview}' })
end

---
--- OIL NVIM
---
require('oil').setup()
vim.keymap.set('n', '-', '<CMD>Oil<CR>', { desc = 'Open parent directory' })

---
--- NEO TREE
---
require('neo-tree').setup {}
vim.keymap.set('n', '<leader><TAB>', '<CMD>Neotree reveal<CR>', { desc = 'Reveal current file in neotree' })
vim.keymap.set('n', '<leader><S-TAB>', '<CMD>Neotree close<CR>', { desc = 'Close neotree' })

---
--- WHICH KEY
---
require('which-key').setup {
  delay = 500,
  icons = {
    mappings = vim.g.have_nerd_font,
    keys = vim.g.have_nerd_font and {} or {
      Up = '<Up> ',
      Down = '<Down> ',
      Left = '<Left> ',
      Right = '<Right> ',
      C = '<C-…> ',
      M = '<M-…> ',
      D = '<D-…> ',
      S = '<S-…> ',
      CR = '<CR> ',
      Esc = '<Esc> ',
      ScrollWheelDown = '<ScrollWheelDown> ',
      ScrollWheelUp = '<ScrollWheelUp> ',
      NL = '<NL> ',
      BS = '<BS> ',
      Space = '<Space> ',
      Tab = '<Tab> ',
      F1 = '<F1>',
      F2 = '<F2>',
      F3 = '<F3>',
      F4 = '<F4>',
      F5 = '<F5>',
      F6 = '<F6>',
      F7 = '<F7>',
      F8 = '<F8>',
      F9 = '<F9>',
      F10 = '<F10>',
      F11 = '<F11>',
      F12 = '<F12>',
    },
  },
  spec = {
    { '<leader>f', group = '[F]ind' },
    { '<leader>t', group = '[T]oggle' },
    { '<leader>h', group = 'Git [H]unk', mode = { 'n', 'v' } },
  },
}

---
--- FFF
---
vim.keymap.set('n', '<leader>ff', function()
  require('fff').find_files()
end, { desc = '[F]ind [F]files' })
vim.keymap.set('n', '<leader>fg', function()
  require('fff').live_grep()
end, { desc = '[F]ind by [G]rep' })
vim.keymap.set('n', '<leader>fw', function()
  require('fff').live_grep_under_cursor()
end, { desc = '[F]ind current [W]ord' })

---
--- TREESITTER
---
do
  local parsers = { 'bash', 'c', 'diff', 'html', 'lua', 'luadoc', 'markdown', 'markdown_inline', 'query', 'vim', 'vimdoc' }
  require('nvim-treesitter').install(parsers)

  ---@param buf integer
  ---@param language string
  local function treesitter_try_attach(buf, language)
    -- Check if a parser exists and load it
    if not vim.treesitter.language.add(language) then
      return
    end
    -- Enable syntax highlighting and other treesitter features
    vim.treesitter.start(buf, language)

    -- Enable treesitter based folds
    -- For more info on folds see `:help folds`
    -- vim.wo.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
    -- vim.wo.foldmethod = 'expr'

    -- Check if treesitter indentation is available for this language, and if so enable it
    -- in case there is no indent query, the indentexpr will fallback to the vim's built in one
    local has_indent_query = vim.treesitter.query.get(language, 'indents') ~= nil

    -- Enable treesitter based indentation
    if has_indent_query then
      vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end

  vim.api.nvim_create_autocmd('FileType', {
    callback = function(args)
      local buf, filetype = args.buf, args.match

      local language = vim.treesitter.language.get_lang(filetype)
      if not language then
        return
      end

      local installed_parsers = require('nvim-treesitter').get_installed 'parsers'
      local available_parsers = require('nvim-treesitter').get_available()

      if vim.tbl_contains(installed_parsers, language) then
        -- Enable the parser if it is already installed
        treesitter_try_attach(buf, language)
      elseif vim.tbl_contains(available_parsers, language) then
        -- If a parser is available in `nvim-treesitter`, auto-install it and enable it after the installation is done
        require('nvim-treesitter').install(language):await(function()
          treesitter_try_attach(buf, language)
        end)
      else
        -- Try to enable treesitter features in case the parser exists but is not available from `nvim-treesitter`
        treesitter_try_attach(buf, language)
      end
    end,
  })

  -- Custom tree sitter languages
  do
    vim.api.nvim_create_autocmd('User', {
      pattern = 'TSUpdate',
      callback = function()
        -- Firestore rules
        require('nvim-treesitter.parsers').rules = {
          install_info = {
            url = 'https://github.com/rojuu/tree-sitter-firebase-rules',
            revision = '038f798fc68314696c59c571bcc022546c3bf790',
            branch = 'main',
            files = { 'src/parser.c' },
            generate_requires_npm = false, -- if stand-alone parser without npm dependencies
            requires_generate_from_grammar = true, -- could regenaret in the repo, but too lazy to do that. At least the grammar file works fine
          },
          filetype = 'rules', -- if filetype does not match the parser name
        }
      end,
    })

    vim.treesitter.language.register('rules', { 'rules' })
    -- TODO: Port this to lua when I'm not lazy
    -- For .rules files the ft was detected as "hog" for some reason
    vim.cmd [[au BufRead,BufNewFile *.rules set filetype=rules]]
  end
end

---
--- FORMATTING
---
do
  require('conform').setup {
    notify_on_error = false,
    format_on_save = function(bufnr)
      if vim.g.disable_autoformat then
        return
      end
      local disable_filetypes = { c = true, cpp = true }
      if disable_filetypes[vim.bo[bufnr].filetype] then
        return nil
      else
        return {
          timeout_ms = 500,
          lsp_format = 'fallback',
        }
      end
    end,
    formatters_by_ft = {
      lua = { 'stylua' },
      javascript = { 'prettierd', 'prettier', stop_after_first = true },
      javascriptreact = { 'prettierd', 'prettier', stop_after_first = true },
      typescript = { 'prettierd', 'prettier', stop_after_first = true },
      typescriptreact = { 'prettierd', 'prettier', stop_after_first = true },
    },
  }

  vim.api.nvim_create_user_command('FormatDisable', function()
    vim.g.disable_autoformat = true
  end, {
    desc = 'Disable autoformat-on-save',
  })
  vim.api.nvim_create_user_command('FormatEnable', function()
    vim.g.disable_autoformat = false
  end, {
    desc = 'Re-enable autoformat-on-save',
  })
  vim.api.nvim_create_user_command('SaveWithoutFormatting', function()
    local disable_autoformat = vim.g.disable_autoformat
    vim.g.disable_autoformat = true

    local ok, err = pcall(vim.cmd.write)
    vim.g.disable_autoformat = disable_autoformat

    if not ok then
      error(err)
    end
  end, {
    desc = 'Save without formatting',
  })

  vim.keymap.set('n', '<leader>F', function()
    require('conform').format { async = true, lsp_format = 'fallback' }
  end, { desc = '[F]ormat buffer' })
end

---
--- AUTOCOMPLETE
---
do
  require('blink-cmp').setup {
    keymap = {
      ['<C-e>'] = { 'hide', 'fallback' },
      ['<CR>'] = { 'accept', 'fallback' },

      ['<Tab>'] = { 'snippet_forward', 'fallback' },
      ['<S-Tab>'] = { 'snippet_backward', 'fallback' },

      ['<Up>'] = { 'select_prev', 'fallback' },
      ['<Down>'] = { 'select_next', 'fallback' },
      ['<C-p>'] = { 'select_prev', 'fallback_to_mappings' },
      ['<C-n>'] = { 'select_next', 'fallback_to_mappings' },

      ['<C-x>'] = { 'show', 'fallback_to_mappings' },

      ['<C-b>'] = { 'scroll_documentation_up', 'fallback' },
      ['<C-f>'] = { 'scroll_documentation_down', 'fallback' },

      ['<C-k>'] = { 'show_signature', 'hide_signature', 'fallback' },
    },

    appearance = {
      nerd_font_variant = 'mono',
    },
    completion = {
      menu = {
        draw = {
          columns = {
            { 'kind_icon', 'label', 'label_description', 'source_name', gap = 1 },
          },
          components = {
            label_description = {
              width = { max = 50 },
            },
            source_name = {
              text = function(ctx)
                return '[' .. ctx.source_name .. ']'
              end,
            },
          },
        },
      },
      documentation = { auto_show = false, auto_show_delay_ms = 500 },
    },
    sources = {
      default = { 'lsp', 'path', 'snippets', 'lazydev' },
      providers = {
        lazydev = { module = 'lazydev.integrations.blink', score_offset = 100 },
      },
    },

    snippets = { preset = 'luasnip' },
    fuzzy = { implementation = 'lua' },
    signature = { enabled = true },
  }
end

---
--- LSP
---
do
  vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('kickstart-lsp-attach', { clear = true }),
    callback = function(event)
      local map = function(keys, func, desc, mode)
        mode = mode or 'n'
        vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = 'LSP: ' .. desc })
      end

      map('gd', vim.lsp.buf.definition, '[G]oto [D]efintion')
      map('grD', vim.lsp.buf.declaration, '[G]oto [D]eclaration')

      local client = vim.lsp.get_client_by_id(event.data.client_id)
      if client and client:supports_method('textDocument/documentHighlight', event.buf) then
        local highlight_augroup = vim.api.nvim_create_augroup('kickstart-lsp-highlight', { clear = false })
        vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
          buf = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.document_highlight,
        })

        vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
          buf = event.buf,
          group = highlight_augroup,
          callback = vim.lsp.buf.clear_references,
        })

        vim.api.nvim_create_autocmd('LspDetach', {
          group = vim.api.nvim_create_augroup('kickstart-lsp-detach', { clear = true }),
          callback = function(event2)
            vim.lsp.buf.clear_references()
            vim.api.nvim_clear_autocmds { group = 'kickstart-lsp-highlight', buf = event2.buf }
          end,
        })
      end

      if client and client:supports_method('textDocument/inlayHint', event.buf) then
        map('<leader>th', function()
          vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled { bufnr = event.buf })
        end, '[T]oggle Inlay [H]ints')
      end
    end,
  })

  --- List of servers to default install on boot
  ---@type table<string, vim.lsp.Config>
  local servers = {
    -- clangd = {},
    -- gopls = {},
    -- pyright = {},
    -- rust_analyzer = {},
    --
    -- Some languages (like typescript) have entire language plugins that can be useful:
    --    https://github.com/pmizio/typescript-tools.nvim
    --
    -- But for many setups, the LSP (`ts_ls`) will work just fine
    -- ts_ls = {},

    stylua = {},

    lua_ls = {
      on_init = function(client)
        client.server_capabilities.documentFormattingProvider = false -- Disable formatting (formatting is done by stylua)

        if client.workspace_folders then
          local path = client.workspace_folders[1].name
          if path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.luarc.json') or vim.uv.fs_stat(path .. '/.luarc.jsonc')) then
            return
          end
        end

        local current_settings = client.config.settings --[[@as lspconfig.settings.lua_ls]]
        client.config.settings.Lua = vim.tbl_deep_extend('force', current_settings.Lua, {
          runtime = {
            version = 'LuaJIT',
            path = { 'lua/?.lua', 'lua/?/init.lua' },
          },
          workspace = {
            checkThirdParty = false,
            -- NOTE: this is a lot slower and will cause issues when working on your own configuration.
            --  See https://github.com/neovim/nvim-lspconfig/issues/3189
            library = vim.api.nvim_get_runtime_file('', true),
          },
        })
      end,
      ---@type lspconfig.settings.lua_ls
      settings = {
        Lua = {
          format = { enable = false }, -- Disable formatting (formatting is done by stylua)
        },
      },
    },
  }
  -- Automatically install LSPs and related tools to stdpath for Neovim
  require('mason').setup {}

  -- Translates between nvim-lspconfig server names and mason.nvim package names (e.g. lua_ls <-> lua-language-server)
  require('mason-lspconfig').setup {
    automatic_enable = true, -- true means any Mason installed LSPs will be auto-enabled
  }

  -- Ensure the servers and tools above are installed
  local ensure_installed = vim.tbl_keys(servers or {})
  vim.list_extend(ensure_installed, {
    -- Could add other tools here for Mason to install
  })

  require('mason-tool-installer').setup { ensure_installed = ensure_installed }

  for name, server in pairs(servers) do
    vim.lsp.config(name, server)
    vim.lsp.enable(name)
  end

  vim.lsp.enable 'gdscript'
end
