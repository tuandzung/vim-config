-- Share language server processes with omp: `lsp-share` connects both to one
-- `lspmux` process, and runs the server directly when it cannot
local launcher = vim.fn.expand('~/.local/bin/lsp-share')
if vim.fn.executable(launcher) ~= 1 then return {} end

-- yamlls, jsonls, vale_ls and kotlin_lsp stay unshared: their settings differ
-- from omp's (kotlin.nvim runs kotlin_lsp with per-project --system-path and
-- JetBrains client capabilities)
local shared = {
  'bashls',
  'clangd',
  'dockerls',
  'docker_compose_language_service',
  'fish_lsp',
  'gitlab_ci_ls',
  'helm_ls',
  'lua_ls',
  'ltex',
  'marksman',
  'neocmake',
  'pyright',
  'regal',
  'ruff',
  'taplo',
  'terraformls',
  'texlab',
  'tilt_ls',
  'tinymist',
  'vacuum',
}

return {
  {
    -- LSP config
    'neovim/nvim-lspconfig',
    opts = function(_, opts)
      -- Only mason-lspconfig enables it: declare it so `setup` sees it
      opts.servers.taplo = opts.servers.taplo or {}

      -- LazyVim calls this with the merged opts, just before configuring
      -- shortcut: a server with its own `setup` entry skips this, call it from
      -- there if a listed server ever gets one
      opts.setup['*'] = function(server, server_opts)
        if not vim.list_contains(shared, server) then return end
        local cmd = server_opts.cmd or vim.lsp.config[server].cmd
        if type(cmd) ~= 'table' then return end
        server_opts.cmd = vim.list_extend({ launcher }, cmd)
        -- omp rewrites open files and updates the same server: send whole
        -- documents, so the two cannot drift apart
        server_opts.flags = vim.tbl_extend(
          'force',
          server_opts.flags or {},
          { allow_incremental_sync = false }
        )
      end
    end,
  },
}
