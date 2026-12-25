-- Live markdown preview in the browser (supports LaTeX math, Mermaid and images)

-- The preview server is a Node app, so its dependencies are installed whenever
-- the plugin is installed or updated. Must be registered before `vim.pack.add`.
vim.api.nvim_create_autocmd('PackChanged', {
  group = vim.api.nvim_create_augroup('custom-markdown-build', { clear = true }),
  callback = function(ev)
    if ev.data.spec.name ~= 'markdown-preview.nvim' or ev.data.kind == 'delete' then return end
    local ok, result = pcall(function()
      return vim.system({ 'yarn', 'install', '--frozen-lockfile' }, { cwd = vim.fs.joinpath(ev.data.path, 'app'), text = true }):wait()
    end)
    if not ok or result.code ~= 0 then
      vim.notify('markdown-preview.nvim build failed:\n' .. (ok and result.stderr or tostring(result)), vim.log.levels.ERROR)
    end
  end,
})

vim.g.mkdp_auto_close = 0 -- Keep the preview open when switching to another buffer

vim.pack.add { 'https://github.com/iamcco/markdown-preview.nvim' }

vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('custom-markdown', { clear = true }),
  pattern = 'markdown',
  callback = function(ev)
    vim.keymap.set('n', '<leader>mp', '<cmd>MarkdownPreviewToggle<CR>', { desc = '[M]arkdown [P]review in browser', buffer = ev.buf })
  end,
})
