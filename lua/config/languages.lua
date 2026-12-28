return {
  -- For all filetypes
  ['*'] = {
    filetypes = { '*' },
    parsers = {},
    formatters = {
      { 'trim_whitespace', command = 'lua', mason = { enabled = false } },
      { 'trim_newlines', command = 'lua', mason = { enabled = false } },
      {
        'condense_blank_lines',
        command = 'sed',
        mason = { enabled = false },
      },
    },
    autopairs = function(_, rule, cond, _)
      local languages_list = require('config.languages')
      local equal_rule_ignored_filetypes = function()
        local result = vim.list_extend({}, languages_list.bash.filetypes)
        result = vim.list_extend(result, languages_list.yaml.filetypes)
        result = vim.list_extend(result, languages_list.dockerfile.filetypes)
        result = vim.list_extend(result, { 'gitattributes' })
        for i, filetype in ipairs(result) do
          result[i] = '-' .. filetype
        end
        return result
      end

      return {
        -- Add spaces between parentheses
        rule(' ', ' ')
          :with_pair(cond.done())
          :replace_endpair(function(opts)
            local pair = opts.line:sub(opts.col - 1, opts.col)
            if vim.tbl_contains({ '()', '{}', '[]' }, pair) then
              return ' ' -- it return space here
            end
            return '' -- return empty
          end)
          :with_move(cond.none())
          :with_cr(cond.none())
          :with_del(function(opts)
            local col = vim.api.nvim_win_get_cursor(0)[2]
            local context = opts.line:sub(col - 1, col + 2)
            return vim.tbl_contains({ '(  )', '{  }', '[  ]' }, context)
          end),
        rule('', ' )')
          :with_pair(cond.none())
          :with_move(function(opts) return opts.char == ')' end)
          :with_cr(cond.none())
          :with_del(cond.none())
          :use_key(')'),
        rule('', ' }')
          :with_pair(cond.none())
          :with_move(function(opts) return opts.char == '}' end)
          :with_cr(cond.none())
          :with_del(cond.none())
          :use_key('}'),
        rule('', ' ]')
          :with_pair(cond.none())
          :with_move(function(opts) return opts.char == ']' end)
          :with_cr(cond.none())
          :with_del(cond.none())
          :use_key(']'),

        -- Add space after comma when have following text after comma
        rule(',', ' ')
          :replace_endpair(function(opts)
            local next_char = opts.line:sub(opts.col, opts.col)
            if next_char:match('%w$') then return ' ' end
            return ''
          end)
          :set_end_pair_length(0),

        -- Add space on equal sign
        rule('=', ' ', equal_rule_ignored_filetypes())
          :with_pair(cond.not_inside_quote())
          :with_pair(function(opts)
            local last_char = opts.line:sub(opts.col - 1, opts.col - 1)
            if last_char:match('[%w%=%s]') then return true end
            return false
          end)
          :replace_endpair(function(opts)
            local prev_2char = opts.line:sub(opts.col - 2, opts.col - 1)
            local next_char = opts.line:sub(opts.col, opts.col)
            next_char = next_char == ' ' and '' or ' '
            if prev_2char:match('%w$') then return '<BS> =' .. next_char end
            if prev_2char:match('%=$') then return next_char end
            if prev_2char:match('=') then return '<BS><BS>=' .. next_char end
            return ''
          end)
          :set_end_pair_length(0)
          :with_move(cond.none())
          :with_del(cond.none()),
      }
    end,
  },
  -- For only non-configured filetypes, effectively with
  -- `conform` and `nvim-lint` plugins
  ---@diagnostic disable-next-line: missing-fields
  ['_'] = {
    filetypes = { '_' },
    linters = {
      { 'compiler', command = 'lua', mason = { enabled = false } },
    },
  },
  -- Programming language
  bash = {
    filetypes = {
      'sh',
      'bats',
      'sh.PKGBUILD',
    },
    parsers = { 'bash' },
    lsp_servers = {
      bashls = {},
      harper_ls = {},
    },
    linters = { 'shellcheck' },
    formatters = {
      'shellcheck',
      { 'shfmt', opts = { prepend_args = { '-i', '2', '-ci', '-bn', '-sr' } } },
    },
    null_ls = {
      {
        'shellcheck',
        type = 'code_actions',
        command = 'shellcheck',
        custom = true,
      },
    },
    endwise = true,
  },
  cpp = {
    filetypes = { 'c', 'cpp' },
    parsers = { 'cpp' },
    lsp_servers = { 'clangd', 'harper_ls' },
    formatters = { 'clang-format' },
    test = { 'neotest-gtest' },
  },
  css = {
    filetypes = { 'css', 'less' },
    parsers = { 'css' },
    lsp_servers = { 'tailwindcss' },
    linters = { 'stylelint' },
    formatters = { 'prettier' },
  },
  fish = {
    filetypes = { 'fish' },
    parsers = { 'fish' },
    lsp_servers = { 'fish_lsp' },
    endwise = true,
  },
  go = {
    filetypes = { 'go' },
    parsers = { 'go' },
    lsp_servers = { 'gopls', 'harper_ls' },
    linters = {
      { 'golangcilint', mason = { package = 'golangci-lint' } },
    },
    formatters = { 'goimports', 'gofumpt' },
    linguist = { 'go' },
  },
  html = {
    filetypes = { 'html' },
    parsers = { 'html' },
    lsp_servers = { 'tailwindcss', 'html', 'harper_ls' },
  },
  java = {
    filetypes = { 'java' },
    parsers = { 'java' },
    lsp_servers = { 'jdtls', 'harper_ls' },
    test = { 'neotest-java' },
  },
  kcl = {
    filetypes = { 'kcl' },
    parsers = { 'kcl' },
    lsp_servers = { 'kclls' },
    linters = {
      { 'kcl', command = 'kcl lint' },
    },
    formatters = { 'kcl' },
  },
  kotlin = {
    filetypes = { 'kotlin' },
    parsers = { 'kotlin' },
    lsp_servers = { 'kotlin_lsp' },
    linters = { 'ktlint' },
    formatters = { 'ktfmt' },
  },
  latex = {
    filetypes = { 'tex' },
    parsers = { 'latex' },
    lsp_servers = { 'ltex', 'texlab', 'vale_ls' },
    linters = { 'vale' },
    formatters = { 'tex-fmt' },
  },
  lua = {
    filetypes = { 'lua' },
    parsers = { 'lua' },
    lsp_servers = { 'lua_ls', 'harper_ls' },
    formatters = { 'stylua' },
    endwise = true,
  },
  python = {
    filetypes = { 'python' },
    parsers = { 'python' },
    lsp_servers = { 'pyright', 'ruff', 'ty' },
    linters = {
      'ruff',
      { 'ty', command = 'ty check' },
    },
    formatters = {
      { 'ruff_fix', command = 'ruff' },
      { 'ruff_organize_imports', command = 'ruff' },
      { 'ruff_format', command = 'ruff' },
    },
    test = { 'neotest-python' },
  },
  rust = {
    filetypes = { 'rust' },
    parsers = { 'rust' },
    lsp_servers = { 'rust_analyzer', 'harper_ls' },
    dap = { 'codelldb' },
  },
  sass = {
    filetypes = { 'scss', 'sass' },
    parsers = { 'scss' },
    lsp_servers = { 'tailwindcss' },
    linters = { 'stylelint' },
    formatters = { 'prettier' },
  },
  scala = {
    filetypes = { 'scala', 'sbt' },
    parsers = { 'scala' },
  },
  sql = {
    filetypes = { 'sql', 'mysql', 'plsql' },
    parsers = { 'sql' },
    linters = { 'sqlfluff' },
    formatters = {
      { 'sqlfluff', opts = { args = { 'format', '-' } } },
    },
  },
  typescript = {
    filetypes = {
      'javascript',
      'typescript',
      'javascriptreact',
      'typescriptreact',
      'javascript.jsx',
      'typescript.tsx',
    },
    parsers = { 'javascript' },
    lsp_servers = { 'vtsls', 'harper_ls', 'eslint-lsp' },
    linters = { 'biome' },
    formatters = { 'biome' },
    dap = { 'js', 'firefox' },
    test = {
      'neotest-jest',
      'neotest-vitest',
      'neotest-playwright',
      'vim-test',
    },
    autopairs = function(filetypes, rule)
      return {
        -- Add parentheses in arrow function
        rule('=>', ' {  }', filetypes)
          :replace_endpair(function(opts)
            local prev_3char = opts.line:sub(opts.col - 3, opts.col - 2)
            local next_char = opts.line:sub(opts.col, opts.col)
            if prev_3char:match('%)$') then
              return '<BS><BS> => {  }' .. next_char
            end
            return ' {  }'
          end)
          :set_end_pair_length(2),
      }
    end,
  },
  typst = {
    filetypes = { 'typst' },
    parsers = { 'typst' },
    lsp_servers = { 'tinymist' },
    formatters = { 'typstyle' },
  },
  -- Tools & Markup
  cmake = {
    filetypes = { 'cmake' },
    parsers = { 'cmake' },
    lsp_servers = { 'neocmake', 'harper_ls' },
    linters = { 'cmakelint' },
    formatters = { 'cmakelang' },
  },
  csv = {
    filetypes = { 'csv' },
    parsers = { 'csv' },
  },
  d2 = {
    filetypes = { 'd2' },
    parsers = {
      {
        'd2',
        install_info = {
          url = 'https://github.com/madmaxieee/tree-sitter-d2',
        },
      },
    },
    formatters = { 'd2' },
  },
  dbml = {
    filetypes = { 'dbml' },
    parsers = {
      {
        'dbml',
        install_info = {
          url = 'https://github.com/dynamotn/tree-sitter-dbml',
        },
      },
    },
  },
  dockerfile = {
    filetypes = { 'dockerfile' },
    parsers = { 'dockerfile' },
    lsp_servers = { 'dockerls' },
    linters = { 'hadolint' },
  },
  gitcommit = {
    filetypes = { 'gitcommit' },
    parsers = { 'gitcommit' },
    lsp_servers = { 'harper_ls' },
    linters = { 'gitlint' },
    null_ls = {
      { 'jira', type = 'completion', command = 'jira', custom = true },
    },
  },
  gitrebase = {
    filetypes = { 'gitrebase' },
    parsers = { 'git_rebase' },
    null_ls = {
      {
        'gitrebase',
        type = 'code_actions',
        command = 'git',
        mason = { enabled = false },
      },
    },
  },
  gomod = {
    filetypes = { 'gomod' },
    parsers = { 'gomod' },
  },
  gosum = {
    filetypes = { 'gosum' },
    parsers = { 'gosum' },
  },
  gowork = {
    filetypes = { 'gowork' },
    parsers = { 'gowork' },
  },
  gotmpl = {
    filetypes = { 'gotmpl' },
    parsers = { 'gotmpl' },
    formatters = {
      { 'injected', command = 'lua', mason = { enabled = false } },
    },
    autopairs = function(filetypes, rule)
      return {
        -- Add parentheses in function
        rule('{{', '  }', filetypes):set_end_pair_length(2),
        rule('{-', '{-  }', filetypes)
          :replace_endpair(function(_) return '<BS><BS>{{-  }' end)
          :set_end_pair_length(2),
      }
    end,
  },
  helm = { -- See `gotmpl`
    filetypes = { 'gotmpl' },
    parsers = { 'helm' },
    lsp_servers = { 'helm_ls' },
    linters = { 'trivy' },
    formatters = {
      { 'injected', command = 'lua', mason = { enabled = false } },
    },
    autopairs = function(filetypes, rule)
      return {
        -- Add parentheses in function
        rule('{{', '  }', filetypes):set_end_pair_length(2),
        rule('{-', '{-  }', filetypes)
          :replace_endpair(function(_) return '<BS><BS>{{-  }' end)
          :set_end_pair_length(2),
      }
    end,
  },
  hyprlang = {
    filetypes = { 'hyprlang' },
    parsers = { 'hyprlang' },
    lsp_servers = { 'hyprls' },
  },
  ipynb = {
    filetypes = { 'ipynb' },
    parsers = { 'ipynb' },
    formatters = { 'jupytext' },
  },
  json = {
    filetypes = { 'json', 'jsonc', 'json5' },
    parsers = { 'json5' },
    lsp_servers = { 'jsonls' },
    linters = { 'jsonlint', 'trivy' },
  },
  justfile = {
    filetypes = { 'just' },
    parsers = { 'just' },
    lsp_servers = { 'just_lsp' },
  },
  kdl = {
    filetypes = { 'kdl' },
    parsers = { 'kdl' },
    formatters = { 'kdlfmt' },
  },
  make = {
    filetypes = { 'config', 'automake', 'make' },
    parsers = { 'make' },
    lsp_servers = { 'autotools_ls' },
  },
  markdown = {
    filetypes = { 'markdown', 'markdown.mdx' },
    parsers = { 'markdown' },
    lsp_servers = { 'marksman', 'harper_ls' },
    linters = { 'markdownlint-cli2' },
    formatters = {
      { 'injected', command = 'lua', mason = { enabled = false } },
      {
        'markdown-toc',
        opts = {
          condition = function(_, ctx)
            for _, line in
              ipairs(vim.api.nvim_buf_get_lines(ctx.buf, 0, -1, false))
            do
              if line:find('<!%-%- toc %-%->') then return true end
            end
          end,
        },
      },
      {
        'markdownlint-cli2',
        opts = {
          condition = function(_, ctx)
            local diag = vim.tbl_filter(
              function(d) return d.source == 'markdownlint' end,
              vim.diagnostic.get(ctx.buf)
            )
            return #diag > 0
          end,
        },
      },
    },
    null_ls = {
      { 'jira', type = 'completion', command = 'jira', custom = true },
    },
  },
  openapi = {
    filetypes = { 'yaml.openapi', 'json.openapi' },
    parsers = { 'yaml', 'json5' },
    lsp_servers = { 'vacuum' },
    linters = { 'yq' },
    formatters = { 'yq' },
  },
  rego = {
    filetypes = { 'rego' },
    parser = 'rego',
    lsp_servers = { 'regal' },
    linters = {
      { 'opa_check', command = 'opa', mason = { package = 'opa' } },
    },
    formatters = {
      { 'opa_fmt', command = 'opa', mason = { package = 'opa' } },
    },
  },
  systemd = {
    filetypes = { 'systemd' },
    parsers = {},
    lsp_servers = { 'systemd_ls' },
  },
  terraform = {
    filetypes = { 'tf', 'terraform', 'terraform-vars' },
    parsers = { 'hcl', 'terraform' },
    lsp_servers = { 'terraformls' },
    linters = { 'tflint', 'trivy' },
    formatters = {
      { 'tofu_fmt', command = 'tofu', mason = { enabled = false } },
    },
  },
  terragrunt = {
    filetypes = { 'terragrunt' },
    parsers = { 'hcl' },
    lsp_servers = { 'terragruntls' },
    formatters = {
      {
        'terragrunt_hclfmt',
        command = 'terragrunt',
        mason = { enabled = false },
      },
    },
  },
  tilt = {
    filetypes = { 'tiltfile' },
    parsers = { 'starlark' },
    lsp_servers = { 'tilt_ls' },
  },
  toml = {
    filetypes = { 'toml' },
    parsers = { 'toml' },
    lsp_servers = { 'taplo', 'harper_ls' },
    formatters = {
      'taplo',
      { 'injected', command = 'lua', mason = { enabled = false } },
    },
    otter = true,
  },
  treesitter = {
    filetypes = { 'scheme' },
    parsers = { 'query' },
  },
  xml = {
    filetypes = { 'xml' },
    parsers = { 'xml' },
  },
  yaml = {
    filetypes = {
      'yaml',
      'yaml.gl-ci',
      'yaml.gh-action',
      'yaml.docker-compose',
    },
    parsers = { 'yaml' },
    lsp_servers = {
      'yamlls',
      'gitlab_ci_ls',
      'gh_actions_ls',
      'docker_compose_language_service',
    },
    linters = { 'yamllint', 'trivy' },
    formatters = {
      'yamlfmt',
      { 'injected', command = 'lua', mason = { enabled = false } },
    },
  },
}
