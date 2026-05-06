-- Auto-require all .lua files in this directory
-- Just drop a file like `plugins/some-plugin.lua` and it's loaded.
for _, file in ipairs(vim.fn.readdir(vim.fn.stdpath("config") .. "/lua/plugins")) do
  if file:match("%.lua$") and file ~= "init.lua" then
    local modname = file:gsub("%.lua$", "")
    local ok, err = pcall(require, "plugins." .. modname)
    if not ok then
      vim.notify("plugins." .. modname .. " failed: " .. err, vim.log.levels.ERROR)
    end
  end
end
