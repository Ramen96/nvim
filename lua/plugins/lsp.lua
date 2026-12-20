-- Python (pyright) and TypeScript are set up by the LazyVim language extras in
-- lua/config/lazy.lua. This file only overrides what differs from those defaults.

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        -- Use the system clangd (Linux: the clang package) when there is one, otherwise Mason's
        -- copy (macOS keeps clangd inside Xcode, off the PATH)
        clangd = {
          mason = vim.fn.executable("clangd") == 0,
        },
      },
    },
  },
}
