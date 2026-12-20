-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.opt.clipboard = "unnamedplus"

vim.g.loaded_perl_provider = 0
vim.g.loaded_ruby_provider = 0

-- Claude Code and the Avante bridge live in ~/.local/bin (see install-linux.sh / install-macos.sh).
-- Add it to Neovim's own PATH so the AI plugins find them even if the shell doesn't have it.
local local_bin = vim.fn.expand("~/.local/bin")
if not (":" .. vim.env.PATH .. ":"):find(":" .. local_bin .. ":", 1, true) then
  vim.env.PATH = local_bin .. ":" .. vim.env.PATH
end
