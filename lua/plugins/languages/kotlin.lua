local language = require('config.languages').kotlin

return {
  {
    -- Let Mason install kotlin-lsp; kotlin.nvim owns its LSP setup
    'neovim/nvim-lspconfig',
    opts = {
      servers = {
        kotlin_lsp = {},
      },
      setup = {
        kotlin_lsp = function() return true end,
      },
    },
  },
  {
    -- JetBrains Kotlin LSP client
    'AlexandrosAlexiou/kotlin.nvim',
    ft = language.filetypes,
    dependencies = {
      'mason-org/mason.nvim',
      'mason-org/mason-lspconfig.nvim',
      'folke/trouble.nvim',
    },
    opts = {},
  },
}
