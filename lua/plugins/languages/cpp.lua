local language = require('config.languages').cpp

return {
  {
    -- LSP config
    'neovim/nvim-lspconfig',
    opts = {
      servers = {
        clangd = {
          keys = {
            {
              '<leader>ch',
              '<cmd>LspClangdSwitchSourceHeader<cr>',
              ft = language.filetypes,
              desc = 'Switch Source/Header (C/C++)',
            },
          },
          -- In order: the nearest `Makefile` or `meson.build` of a recursive
          -- build sits in every subdirectory, and would start a clangd -- and
          -- an index -- per directory, so they only count outside a repository
          root_markers = {
            { '.clangd', 'compile_commands.json', 'compile_flags.txt' },
            { 'configure.ac', 'configure.in', 'meson_options.txt' },
            '.git',
            { 'Makefile', 'config.h.in', 'meson.build', 'build.ninja' },
          },
          capabilities = {
            offsetEncoding = { 'utf-16' },
          },
          cmd = {
            'clangd',
            '--background-index',
            '--clang-tidy',
            '--header-insertion=iwyu',
            '--completion-style=detailed',
            '--function-arg-placeholders',
            '--fallback-style=llvm',
          },
          init_options = {
            usePlaceholders = true,
            completeUnimported = true,
            clangdFileStatus = true,
          },
        },
        harper_ls = {},
      },
    },
  },
}
