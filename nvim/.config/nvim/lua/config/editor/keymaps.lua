-- Leader Key setup
vim.g.mapleader = ' '

-- Basic editor functions
vim.keymap.set('n', '<leader>w', ':set wrap!<CR>', { desc = "toggle wrap lines" })
vim.keymap.set('n', '<leader>sv', ':vsplit | terminal<CR>', { desc = "open virtical terminal" })
vim.keymap.set('n', '<leader>sh', ':split | terminal<CR>', { desc = "open horizantal terminal" })
vim.keymap.set('n', '<leader>ai', function()
    vim.cmd("set splitbelow")
    vim.opt.splitbelow = true
    vim.cmd("split | terminal claude")
    vim.cmd("startinsert")
    vim.cmd("set nosplitbelow")
end, { desc = "open Claude Code in horizontal split" })
-- vim.keymap.set("n", "<leader>pv", vim.cmd.Ex, { desc = "Exit to file tree :Ex" })
vim.keymap.set("n", "<leader>pv", ":Oil<CR>", { desc = "Exit to file tree :Ex" })
vim.keymap.set("n", "<leader>so", vim.cmd.so, { desc = "Source current file :so" })
vim.keymap.set('n', '<S-CR>', 'o<Esc>', { desc = "Insert line below" })
vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { desc = "LSP Rename" })
vim.keymap.set('n', '<leader>ef', ':NvimTreeToggle<CR>', { desc = "Toggle nvim-tree" })
vim.keymap.set("n", "<Esc>", "<cmd>nohlsearch<CR>", { desc = "Clear search highlights" })
vim.keymap.set("v", "<leader>st", ":sort<CR>", { desc = "Sort highlighted text" })

-- Movement Keys
vim.keymap.set("v", "J", ":m '>+1<CR>gv=gv")
vim.keymap.set("v", "K", ":m '<-2<CR>gv=gv")

-- clipboard options
vim.keymap.set("n", "<leader>Y", [["+Y]], { desc = "copy line to system clipboard" })
vim.keymap.set({ "n", "v" }, "<leader>y", [["+y]], { desc = "copy muliple lines to system clipboard" })

-- Custom commands
vim.cmd("command! Q q")
vim.cmd("command! W w")
vim.cmd("command! Wq wq")
vim.cmd("command! X x")
