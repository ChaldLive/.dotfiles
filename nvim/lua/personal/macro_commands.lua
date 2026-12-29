-- ~/.config/nvim/lua/personal/macro_commands.lua
-- :Macro <module>.<function> [args...]   e.g. :Macro prose.insert_table 4 3 yes
local function collect_all_macros()
	local macros = require("personal.macros")
	local list = {}

	for mod_name, mod in pairs(macros) do
		for fn_name, _ in pairs(mod) do
			table.insert(list, mod_name .. "." .. fn_name)
		end
	end

	table.sort(list)
	return list
end

vim.api.nvim_create_user_command("Macro", function(opts)
	local macros = require("personal.macros")
	local name = table.remove(opts.fargs, 1)
	local parts = vim.split(name, ".", { plain = true })

	local mod = macros[parts[1]]
	local fn = mod and mod[parts[2]]

	if fn then
		fn(unpack(opts.fargs))
	else
		vim.notify("Unknown macro: " .. name, vim.log.levels.WARN)
	end
end, {
	nargs = "+",
	complete = function(arglead, cmdline)
		-- only complete the macro name, not its arguments
		if #vim.split(cmdline, "%s+", { trimempty = false }) > 2 then
			return {}
		end
		return vim.tbl_filter(function(m)
			return vim.startswith(m, arglead)
		end, collect_all_macros())
	end,
})
