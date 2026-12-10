vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

vim.opt.number = true

-- Enable mouse mode, can be useful for resizing splits
vim.opt.mouse = 'a'

-- Sync clipboard with OS
vim.opt.clipboard = 'unnamedplus'

-- Save undo history
vim.opt.undofile = true

-- Case-insensitive searching UNLESS \C or one or more capital letters in the search term
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Configure how new splits should be opened
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Highlight the line where cursor is at
vim.opt.cursorline = true

-- Minimal number of screen lines to keep above and below the cursor
vim.opt.scrolloff = 10

-- Combines cmd line and status line.
vim.opt.cmdheight = 0

vim.opt.termguicolors = true

-- Show hex-char@column-number in ruler in statusline.
vim.opt.rulerformat = '0x%B@%c'

vim.keymap.set('n', '<Esc><Esc>', function()
  vim.cmd('nohlsearch')
  vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace('nvim.multicursor'), 0, -1)
end, { desc = 'Clear highlights and multicursor' })

vim.keymap.set('n', '<leader>h', '<C-w><C-h>', { desc = 'Move focus to the left window' })
vim.keymap.set('n', '<leader>l', '<C-w><C-l>', { desc = 'Move focus to the right window' })
vim.keymap.set('n', '<leader>j', '<C-w><C-j>', { desc = 'Move focus to the lower window' })
vim.keymap.set('n', '<leader>k', '<C-w><C-k>', { desc = 'Move focus to the upper window' })

-- Better indenting in visual mode.
vim.keymap.set('v', '<', '<gv', { desc = 'Stay in visual mode after indenting in visual mode' })
vim.keymap.set('v', '>', '>gv', { desc = 'Stay in visual mode after indenting in visual mode' })

vim.keymap.set('n', '<leader>q', '<CMD>bd<CR>', { desc = 'Buffer delete' })

vim.keymap.set('n', '<leader>/', 'gccj', { remap = true, desc = 'Comment current line and move down' })
vim.keymap.set('v', '<leader>/', 'gc', { remap = true, desc = 'Comment current selection' })

-- Select outward/inward.
vim.keymap.set('v', 'v', 'an', { remap = true, desc = 'Select outward' })
vim.keymap.set('v', 'V', 'in', { remap = true, desc = 'Select inward' })

-- surround
vim.keymap.set('v', '`', 'c`<ESC>pa`<ESC>')
vim.keymap.set('v', '(', 'c(<ESC>pa)<ESC>')
vim.keymap.set('v', "'", "c'<ESC>pa'<ESC>")
vim.keymap.set('v', '"', 'c"<ESC>pa"<ESC>')

-- Disable annoying/unused keymappings.
vim.keymap.set('n', 'q:', '<Nop>')

-- Copy content
vim.api.nvim_create_user_command(
  'CopyFileContent',
  function() vim.cmd('%y+') end,
  { desc = 'Copy file content to clipboard' }
)

vim.keymap.set('n', '<leader>cc', '<CMD>CopyFileContent<CR>', { desc = 'Copy file content to clipboard' })

-- Copy filename
vim.api.nvim_create_user_command('CopyFilename', function()
  local filename = vim.fn.expand('%:p')
  vim.fn.setreg('+', filename)
  vim.notify(string.format('Copied file name %s to clipboard.', filename), 'info')
end, { desc = 'Copy absolute file path' })

vim.keymap.set('n', '<leader>cf', '<CMD>CopyFilename<CR>', { desc = 'Copy absolute file path' })

-- Highlight when yanking text
vim.api.nvim_create_autocmd('TextYankPost', {
  desc = 'Highlight when yanking (copying) text',
  group = vim.api.nvim_create_augroup('highlight-yank', { clear = true }),
  callback = function() vim.hl.on_yank() end,
})

-- Run file
vim.api.nvim_create_user_command('RunFile', function()
  local run_cmds = {
    python = 'python',
    sh = 'bash',
    go = 'go run',
    rust = 'cargo run',
  }

  local ft = vim.bo.filetype
  local file = vim.fn.expand('%')
  local cmd = run_cmds[ft]

  if not cmd then
    print('No run command defined for filetype: ' .. ft)
    return
  end

  local run_cmd = cmd .. ' ' .. file

  vim.notify('Running ' .. run_cmd)

  Snacks.terminal(run_cmd, {
    interactive = true,
    auto_close = false,
    win = {
      position = 'right',
    },
  })
end, { desc = 'Run current file' })

vim.keymap.set('n', '<leader>rf', '<CMD>RunFile<CR>', { desc = 'Run current file' })

-- Go to last location when opening a buffer
vim.api.nvim_create_autocmd('BufReadPost', {
  group = vim.api.nvim_create_augroup('last_loc', { clear = true }),
  callback = function()
    local mark = vim.api.nvim_buf_get_mark(0, '"')
    local lcount = vim.api.nvim_buf_line_count(0)
    if mark[1] > 0 and mark[1] <= lcount then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

-- This makes sure cursorHold triggered sooner.
vim.opt.updatetime = 500
vim.api.nvim_create_autocmd('CursorHold', {
  callback = function()
    vim.diagnostic.open_float({
      border = 'rounded',
      source = true,
      scope = 'cursor',
      focus = false,
    })
  end,
})

-- Settings up following rules for Markdown files.
-- - New line after 80 chars in current line.
-- - Show column line at col 80.
vim.api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function()
    vim.opt_local.textwidth = 80
    vim.opt_local.colorcolumn = { 80 }
  end,
})

-- Open scratch buffer
vim.keymap.set('n', '<leader>.', function()
  Snacks.picker.select(
    {
      { name = 'json', ft = 'json' },
      { name = 'markdown', ft = 'md' },
      { name = 'shell', ft = 'sh' },
      { name = 'python', ft = 'py' },
      { name = 'golang', ft = 'go' },
      { name = 'yaml', ft = 'yaml' },
    },
    { prompt = 'Create or open scratch buffer', format_item = function(item) return item.name end },
    function(selected, _)
      if selected then
        vim.cmd('edit ' .. vim.fn.stdpath('data') .. '/scratch/scratch.' .. selected.ft)
      end
    end
  )
end, { desc = 'Select scratch buffers' })

vim.diagnostic.config({
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = ' ',
      [vim.diagnostic.severity.WARN] = ' ',
      [vim.diagnostic.severity.INFO] = ' ',
      [vim.diagnostic.severity.HINT] = ' ',
    },
    priority = 2,
  },
})

-- Install `lazy.nvim` plugin manager
local lazypath = vim.fn.stdpath('data') .. '/lazy/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
  local lazyrepo = 'https://github.com/folke/lazy.nvim.git'
  local out = vim.fn.system({ 'git', 'clone', '--filter=blob:none', '--branch=stable', lazyrepo, lazypath })
  if vim.v.shell_error ~= 0 then
    error('Error cloning lazy.nvim:\n' .. out)
  end
end
vim.opt.rtp:prepend(lazypath)

---@type LazyPluginSpec[]
local plugins = {
  { 'tpope/vim-sleuth' }, -- Detect tab / space automatically

  {
    -- For git signs
    'echasnovski/mini.diff',
    opts = {
      view = {
        style = 'sign',
        priority = 1,
      },
      mappings = {
        -- Map reset hunks to <leader>gh instead of gH
        reset = '<leader>gh',
      },
    },
  },

  {
    -- For auto close parentheses
    'windwp/nvim-autopairs',
    event = 'InsertEnter',
    opts = {},
  },

  {
    'folke/lazydev.nvim',
    ft = 'lua',
    opts = {
      library = {
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
      },
    },
  },

  {
    'saghen/blink.cmp',
    dependencies = 'rafamadriz/friendly-snippets',
    version = '*',
    ---@module 'blink.cmp'
    ---@type blink.cmp.Config
    opts = {
      keymap = {
        preset = 'enter',
        ['<S-Tab>'] = { 'select_prev', 'snippet_backward', 'fallback' },
        ['<Tab>'] = { 'select_next', 'snippet_forward', 'fallback' },
      },
      signature = {
        enabled = true,
        window = { border = 'rounded' },
      },
      completion = {
        list = {
          selection = {
            auto_insert = false,
          },
        },
        menu = {
          border = 'rounded',
          draw = {
            columns = { { 'label', 'label_description', gap = 1 }, { 'kind_icon', 'kind', gap = 1 } },
          },
        },
        documentation = {
          auto_show = true,
          window = { border = 'rounded' },
        },
      },
      cmdline = {
        completion = {
          list = {
            selection = {
              -- With preselect = true, selecting first entry is not straightforward.
              -- On pressing Tab, the 2nd entry is selected.
              -- On pressing enter, currently typed input is sent as command.
              preselect = false,
            },
          },
        },
      },
    },
  },

  {
    'neovim/nvim-lspconfig',
    config = function()
      vim.lsp.enable('gopls')
      vim.lsp.enable('golangci_lint_ls')
      vim.lsp.enable('harper_ls')
      vim.lsp.enable('lua_ls')
      vim.lsp.enable('pyright')
      vim.lsp.enable('yamlls')
      vim.lsp.enable('bashls')
      vim.lsp.enable('protols')
      vim.lsp.enable('jsonls')

      vim.lsp.config('protols', {
        -- In some projects, we use `proto` directory as root.
        root_markers = { 'proto' },
      })

      vim.lsp.config('harper_ls', {
        settings = {
          ['harper-ls'] = {
            userDictPath = vim.fn.expand('~/dotfiles/harper/.config/harper-ls/dictionary.txt'),
          },
        },
      })

      vim.api.nvim_create_autocmd('LspAttach', {
        callback = function()
          vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { desc = '[LSP] Go to definition' })
          vim.keymap.set('n', '<leader>rn', vim.lsp.buf.rename, { desc = '[LSP] Rename' })
        end,
      })
    end,
  },

  {
    'scalameta/nvim-metals',
    ft = { 'scala', 'sbt', 'java' },
    opts = function()
      local metals_config = require('metals').bare_config()
      metals_config.on_attach = function(client, bufnr)
        -- your on_attach function
      end
      metals_config.settings = {
        serverVersion = '2.0.0-M2',
        serverProperties = { '-Xmx4g' },
      }

      return metals_config
    end,
    config = function(self, metals_config)
      local nvim_metals_group = vim.api.nvim_create_augroup('nvim-metals', { clear = true })
      vim.api.nvim_create_autocmd('FileType', {
        pattern = self.ft,
        callback = function() require('metals').initialize_or_attach(metals_config) end,
        group = nvim_metals_group,
      })
    end,
  },

  {
    -- For formatting
    'stevearc/conform.nvim',
    dependencies = 'folke/snacks.nvim',
    config = function()
      Snacks.toggle
        .new({
          id = 'format_on_save',
          name = 'Format on Save',
          get = function() return not vim.g.disable_autoformat end,
          set = function(state) vim.g.disable_autoformat = not state end,
        })
        :map('<leader>uf')

      Snacks.toggle.option('wrap', { name = 'wrap' }):map('<leader>uw')

      ---@module 'conform'
      ---@type conform.setupOpts
      local opts = {
        formatters_by_ft = {
          lua = { 'stylua' },
          go = {
            'goimports', -- removal of unused imports
            'gci', -- better ordering of imports
            'gofumpt', -- formatting in general
          },
          markdown = { 'markdownlint-cli2' },
          sh = { 'shellcheck', 'shfmt' },
          zsh = { 'shfmt' },
          json = { 'jq' },
          jsonc = { 'jq' },
          toml = { 'tombi' },
          dockerfile = { 'dockerfmt' },
          yaml = { 'yamlfmt' },
        },
        format_on_save = function()
          -- Disable with a global or buffer-local variable
          if vim.g.disable_autoformat then
            return
          end
          return { timeout_ms = 5000, lsp_format = 'fallback' }
        end,
        formatters = {
          gci = {
            prepend_args = {
              -- Order for sorting imports
              '-s',
              'standard', -- Std packages first.
              '-s',
              'default', -- Then packages that do not match any group.
              '-s',
              'localmodule', -- Then local packages.
            },
          },
        },
      }

      require('conform').setup(opts)
    end,
  },

  {
    'zenbones-theme/zenbones.nvim',
    dependencies = { 'rktjmp/lush.nvim' },
    lazy = false,
    config = function()
      vim.opt.background = 'light'
      vim.cmd.colorscheme('seoulbones')
      vim.api.nvim_set_hl(0, 'LspSignatureActiveParameter', { bg = '#AAAAAA', bold = true })
    end,
  },

  {
    'mcauley-penney/visual-whitespace.nvim',
    config = true,
  },

  {
    'linrongbin16/gitlinker.nvim',
    keys = {
      { '<leader>gb', '<cmd>GitLink!<cr>', mode = { 'n', 'v' }, desc = 'Open git link' },
    },
    cmd = 'GitLink',
    config = true,
  },

  {
    'folke/snacks.nvim',
    lazy = false,
    dependencies = 'nvim-tree/nvim-web-devicons',
    -----@module 'snacks'
    ---@type snacks.Config
    opts = {
      explorer = { enabled = true },
      indent = {
        enabled = true,
        -- Disable indent line for Markdown filetype
        filter = function(buf) return vim.bo[buf].filetype ~= 'markdown' end,
      },
      input = { enabled = true },
      notifier = { enabled = true },
      picker = {
        enabled = true,
        layout = 'select',
        win = {
          input = {
            keys = {
              ['<S-CR>'] = { 'edit_vsplit', mode = { 'i', 'n' } },
            },
          },
        },
        sources = {
          explorer = {
            hidden = true,
          },
          grep = {
            hidden = true,
          },
          files = {
            hidden = true,
          },
        },
      },
      scratch = {
        filekey = {
          cwd = false,
          branch = false,
          count = false,
        },
      },
      lazygit = {
        win = {
          width = 0,
          height = 0,
        },
      },
    },
    keys = {
      { '<leader>pe', function() Snacks.explorer() end, desc = 'File Explorer' },
      { '<leader>pr', function() Snacks.picker.resume() end, desc = 'Resume last picker' },
      { '<leader>pp', function() Snacks.picker() end, desc = 'Snacks pickers' },
      { '<leader>pg', function() Snacks.picker.grep({ layout = 'vertical' }) end, desc = 'Grep' },
      { '<leader>pf', function() Snacks.picker.files() end, desc = 'Find Files' },
      { '<leader>pd', function() Snacks.picker.diagnostics_buffer() end, desc = 'Buffer Diagnostics' },
      { '<leader>pb', function() Snacks.picker.buffers() end, desc = 'Buffers picker' },
      { 'gd', function() Snacks.picker.lsp_definitions() end, desc = 'Goto Definition' },
      { 'gD', function() Snacks.picker.lsp_declarations() end, desc = 'Goto Declaration' },
      { '<leader>gl', function() Snacks.lazygit() end, desc = 'Lazygit' },
      {
        'gr',
        function() Snacks.picker.lsp_references() end,
        desc = 'LSP References',
        nowait = true,
      },
      { '<leader>i', function() Snacks.notifier.show_history() end, desc = 'Notification History' },
      { '<leader>tt', '<CMD>hide<CR>', desc = 'Terminal toggle', ft = 'snacks_terminal' },
      {
        '<leader>tn',
        function()
          local max_count = 0
          local terminals = Snacks.terminal.list()
          for _, terminal in ipairs(terminals) do
            if terminal.id > max_count then
              max_count = terminal.id
            end
          end
          Snacks.terminal.open(nil, { count = max_count + 1 })
        end,
        desc = 'New terminal',
      },
      {
        '<leader>tp',
        function()
          local terminals = Snacks.terminal.list()
          local items = {}

          for _, term in ipairs(terminals) do
            local term_id = vim.b[term.buf].snacks_terminal and vim.b[term.buf].snacks_terminal.id
            local title = vim.b[term.buf].term_title
            local label = string.format('Terminal %s: %s', term_id, title)
            table.insert(items, {
              term = term,
              label = label,
            })
          end

          Snacks.picker.select(items, {
            prompt = 'Terminals pick',
            format_item = function(item) return item.label end,
          }, function(selected)
            if not selected then
              return
            end

            if selected.term:valid() then
              vim.api.nvim_set_current_win(selected.term.win)
            else
              selected.term:show()
            end
          end)
        end,
        desc = 'Manage terminals',
      },
    },
  },

  {
    'brianhuster/live-preview.nvim',
    dependencies = {
      'folke/snacks.nvim',
    },
  },

  {
    'folke/noice.nvim',
    event = 'VeryLazy',
    opts = {
      lsp = {
        -- Override Markdown rendering so that **cmp** and other plugins use **Treesitter**
        override = {
          ['vim.lsp.util.convert_input_to_markdown_lines'] = true,
          ['vim.lsp.util.stylize_markdown'] = true,
        },
        hover = {
          enabled = true,
          silent = false, -- set to true to not show a message if hover is not available
          view = nil, -- when nil, use defaults from documentation
          opts = {}, -- merged with defaults from documentation
        },
        signature = {
          enabled = true,
          auto_open = {
            enabled = true,
            trigger = true, -- Automatically show signature help when typing a trigger character from the LSP
            luasnip = true, -- Will open signature help when jumping to Luasnip insert nodes
            throttle = 50, -- Debounce LSP signature help request by 50 milliseconds
          },
          view = nil, -- when nil, use defaults from documentation
          opts = {}, -- merged with defaults from documentation
        },
      },
      -- You can enable a preset for easier configuration
      presets = {
        bottom_search = true, -- Use a classic bottom cmdline for search
        command_palette = true, -- Position the cmdline and popupmenu together
        long_message_to_split = true, -- long messages will be sent to a split
        inc_rename = false, -- Enables an input dialog for inc-rename.nvim
        lsp_doc_border = false, -- Add a border to hover docs and signature help
      },
      views = {
        cmdline_popup = {
          position = {
            row = '10%',
          },
        },
      },
    },
    dependencies = {
      'MunifTanjim/nui.nvim',
      'rcarriga/nvim-notify',
    },
  },

  {
    -- Highlight work currently under the cursor at other places as well.
    'RRethy/vim-illuminate',
  },

  {
    -- Show connected LSP clients at top right corner.
    'b0o/incline.nvim',
    dependencies = 'stevearc/conform.nvim',
    config = function()
      require('incline').setup({
        render = function()
          local status_elements = {}

          -- Show macro recording status
          local recording = vim.fn.reg_recording()
          if recording ~= '' then
            table.insert(status_elements, { '  Recording @' .. recording .. ' ', group = 'DiagnosticWarn' })
            table.insert(status_elements, { ' | ' })
          end

          -- Collect formatters from conform.nvim
          local conform = require('conform')
          local formatters = conform.list_formatters(0)
          if #formatters > 0 then
            local formatter_names = {}
            for _, formatter in ipairs(formatters) do
              table.insert(formatter_names, formatter.name)
            end

            table.insert(status_elements, { ' ' .. table.concat(formatter_names, ', '), group = 'Keyword' })
          end

          -- Collect LSP servers attached.
          local lsp_clients = vim.lsp.get_clients({ bufnr = 0 })
          local lsp_client_names = {}
          for _, client in ipairs(lsp_clients) do
            table.insert(lsp_client_names, client.name)
          end

          if #lsp_clients > 0 then
            if #status_elements > 0 then
              table.insert(status_elements, { ' | ' })
            end

            table.insert(status_elements, { ' ' .. table.concat(lsp_client_names, ', '), group = 'Keyword' })
          end

          return status_elements
        end,
      })
    end,
  },

  {
    -- Highlights color codes with their actual color (like black color for #000).
    'catgoose/nvim-colorizer.lua',
    config = function()
      require('colorizer').setup({
        options = {
          parsers = { css = true },
        },
      })
    end,
  },

  {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    opts = {
      preset = 'helix',
      filter = function(mapping)
        -- Mapping which I do not want to see.
        local hidden = {
          ['<leader>h'] = true,
          ['<leader>l'] = true,
          ['<leader>j'] = true,
          ['<leader>k'] = true,
          ['b'] = true,
          ['B'] = true,
          ['h'] = true,
          ['j'] = true,
          ['l'] = true,
          ['k'] = true,
        }
        return not hidden[mapping.lhs]
      end,
    },
    keys = function()
      local wk = require('which-key')
      return {
        { '<leader>?', function() wk.show() end, desc = 'Which Key' },
        { '<C-/>', function() wk.show() end, mode = 'i', desc = 'Which Key' },
      }
    end,
  },

  {
    -- Ensure that yaml-language-server does not kick in when editing helm file.
    'towolf/vim-helm',
    ft = 'helm',
  },

  {
    'ramilito/kubectl.nvim',
    version = '2.*',
    dependencies = 'saghen/blink.download',
    config = true,
  },

  {
    'mfussenegger/nvim-dap',
    dependencies = {
      {
        'leoluz/nvim-dap-go',
        opts = {},
      },
      {
        'igorlfs/nvim-dap-view',
        lazy = false,
        version = '1.*',
        ---@module 'dap-view'
        ---@type dapview.Config
        opts = {
          winbar = {
            show = true,
            controls = {
              enabled = true,
              buttons = { 'play', 'step_over', 'step_into', 'run_last', 'terminate' },
            },
          },
        },
      },
    },
    keys = {
      { '<leader>b', function() require('dap').toggle_breakpoint() end, desc = 'Toggle breakpoint' },
    },
    config = function()
      vim.fn.sign_define('DapBreakpoint', { text = '', texthl = 'DiagnosticError' })
      vim.fn.sign_define('DapBreakpointRejected', { text = '', texthl = 'DiagnosticWarn' })
      vim.fn.sign_define('DapStopped', { text = '', texthl = 'DiagnosticError', linehl = 'DapStoppedLine' })
      vim.api.nvim_set_hl(0, 'DapStoppedLine', { bg = '#FADAD1' })
    end,
  },

  {
    'nvim-treesitter/nvim-treesitter',
    branch = 'main',
    lazy = false,
    build = ':TSUpdate',
    config = function()
      require('nvim-treesitter').install({
        'go',
        'bash',
        'python',
        'diff',
        'dockerfile',
        'jsonnet',
        'just',
        'markdown',
        'markdown_inline',
        'scala',
        'sql',
        'yaml',
        'lua',
        'html',
        'css',
        'vimdoc',
        'json',
      })
    end,
  },

  {
    'rachartier/tiny-code-action.nvim',
    dependencies = 'folke/snacks.nvim',
    event = 'LspAttach',
    config = function()
      require('tiny-code-action').setup({
        backend = 'delta',
      })
    end,
    keys = {
      { '<leader>ca', function() require('tiny-code-action').code_action({}) end, { desc = '[LSP] Code Actions' } },
    },
  },

  {
    'yousefhadder/markdown-plus.nvim',
    ft = 'markdown',
    opts = {},
  },

  {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    dependencies = { { 'mason-org/mason.nvim', opts = {} } },
    opts = {
      ensure_installed = {
        'gopls',
        'golangci-lint',
        'golangci-lint-langserver',
        'harper-ls',
        'stylua',
        'lua-language-server',
        'pyright',
        'yaml-language-server',
        'bash-language-server',
        'protols',
        'json-lsp',
        'goimports',
        'gci',
        'gofumpt',
        'markdownlint-cli2',
        'shellcheck',
        'shfmt',
        'jq',
        'dockerfmt',
        'tombi',
        'yamlfmt',
        'delve',
      },
    },
  },
}

require('lazy').setup(plugins)
