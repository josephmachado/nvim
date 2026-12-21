-- Start the servers defined in lsp/*.lua
vim.lsp.enable({ 'pyright', 'ruff' })

-- \d: list all diagnostics in this file
vim.keymap.set('n', '<leader>d', vim.diagnostic.setloclist)

-- Runs every time a language server attaches to a buffer
vim.api.nvim_create_autocmd('LspAttach', {
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    local buf = args.buf

    -- gd: go to definition; \f: format file (only in LSP buffers)
    vim.keymap.set('n', 'gd', vim.lsp.buf.definition, { buffer = buf })
    vim.keymap.set('n', '<leader>f', vim.lsp.buf.format, { buffer = buf })

    -- Let Pyright handle hover (K) instead of Ruff
    if client.name == 'ruff' then
      client.server_capabilities.hoverProvider = false
    end

    -- Built-in completion menu, popping up as you type
    if client:supports_method('textDocument/completion') then
      vim.lsp.completion.enable(true, client.id, buf, { autotrigger = true })
    end
  end,
})
