require("todo-comments").setup()

local herdr = require "herdr-nvim"
herdr.setup {
  keymaps = false,
  clear_after_send = true,
}

vim.keymap.set("n", "<leader>hc", herdr.comment_line, { desc = "Herdr: Comment Line" })
vim.keymap.set("x", "<leader>hc", herdr.comment_selection, { desc = "Herdr: Comment Selection" })
vim.keymap.set("n", "<leader>hl", "<cmd>Herdr list<cr>", { desc = "Herdr: List Comments" })
vim.keymap.set("n", "<leader>hs", "<cmd>Herdr send<cr>", { desc = "Herdr: Paste Comments to Agent" })
vim.keymap.set("n", "<leader>hS", "<cmd>Herdr submit<cr>", { desc = "Herdr: Send Comments to Agent" })
vim.keymap.set("n", "<leader>hi", herdr.ref_line, { desc = "Herdr: Reference Line at Agent Cursor" })
vim.keymap.set("x", "<leader>hi", herdr.ref_selection, { desc = "Herdr: Reference Selection at Agent Cursor" })

require("ts_context_commentstring").setup {
  enable_autocmd = false,
}

require("nvim-ts-autotag").setup()

require("gitsigns").setup {
  current_line_blame = true,
}
