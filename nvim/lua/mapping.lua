
-- terminal
-- vim.keymap.set('n', '<leader>sh', '<cmd>terminal<cr>')
vim.keymap.set('t', '<C-[>', '<C-\\><C-n>')

vim.keymap.set('n', '<leader>cc', '<cmd>ClaudeCode<CR>', { desc = 'Toggle Claude Code' })
vim.keymap.set('x', '<leader>cs', '<cmd>ClaudeCodeSend<CR>', { desc = 'Send selection' })
pcall(vim.keymap.del, 't', '<Esc>')
