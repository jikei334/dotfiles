
-- terminal
-- vim.keymap.set('n', '<leader>sh', '<cmd>terminal<cr>')
vim.keymap.set('t', '<C-[>', '<C-\\><C-n>')

vim.keymap.set('n', '<leader>cc', '<cmd>ClaudeCode<CR>')
vim.keymap.set('x', '<leader>cs', '<cmd>ClaudeCodeSend<CR>')
pcall(vim.keymap.del, 't', '<Esc>')
