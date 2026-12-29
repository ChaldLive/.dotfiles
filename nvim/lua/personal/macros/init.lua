-- ~/.config/nvim/lua/personal/macros/init.lua
local M = {}

local macro_dir = vim.fn.stdpath("config") .. "/lua/personal/macros"

for _, file in ipairs(vim.fn.readdir(macro_dir)) do
	if file:match("%.lua$") and file ~= "init.lua" then
		local name = file:gsub("%.lua$", "")
		M[name] = require("personal.macros." .. name)
	end
end

return M
