vim.pack.add({
  { src = "https://github.com/nvim-treesitter/nvim-treesitter", name = "nvim-treesitter" },
})

-- NOTE: 0.10+ 起 treesitter 高亮在 parser 存在时自动启动,此 autocmd 为冗余,暂时注释验证
-- vim.api.nvim_create_autocmd("FileType", {
--   pattern = "*",
--   callback = function(ev)
--     local lang = vim.treesitter.language.get_lang(vim.bo[ev.buf].filetype)
--     if lang and vim.treesitter.language.add(lang) then
--       vim.treesitter.start(ev.buf, lang)
--     end
--   end,
-- })
