return {
  {
    -- LSP config
    'neovim/nvim-lspconfig',
    opts = {
      servers = {
        neocmake = {},
        harper_ls = {},
      },
    },
  },
}
