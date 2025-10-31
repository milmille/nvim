vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

require("config.lazy")

vim.opt.number = true
vim.opt.relativenumber = true

vim.opt.scrolloff = 10

vim.opt.shiftwidth = 3
vim.opt.softtabstop = 3
vim.opt.expandtab = true
vim.opt.tabstop = 3

vim.opt.clipboard = 'unnamedplus'

vim.opt.cursorline = true

vim.g.have_nerd_font = true

vim.opt.showmode = false

vim.opt.breakindent = true

vim.opt.undofile = true

vim.opt.swapfile = false

vim.opt.signcolumn = 'yes'

vim.opt.list = true
vim.opt.listchars = { tab = '» ', trail = '·', nbsp = '␣' }

-- Set highlight on search, but clear on pressing <Esc> in normal mode
vim.opt.hlsearch = true
vim.keymap.set('n', '<Esc>', '<cmd>nohlsearch<CR>')

-- source this file
vim.keymap.set("n", "<space><space>x", "<cmd>source %<CR>")

vim.keymap.set('n', '<leader>e', vim.diagnostic.open_float, { desc = 'Show diagnostic [E]rror messages' })
