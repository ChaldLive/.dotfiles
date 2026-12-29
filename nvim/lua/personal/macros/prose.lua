-- ~/.config/nvim/lua/personal/macros/prose.lua
-- Every function here is also reachable via `:Macro prose.<name> [args...]`,
-- so all arguments arrive as optional strings.
local M = {}

-- Reflow the current paragraph to a given width (default 80).
-- Uses `gw` rather than `gq`: LazyVim points 'formatexpr' at conform, which
-- would hand the paragraph to prettier and ignore the width entirely.
function M.reflow(width)
	width = tonumber(width) or 80
	local tw = vim.bo.textwidth
	vim.bo.textwidth = width
	vim.cmd("normal! gwap")
	vim.bo.textwidth = tw
end

-- Swap single <-> double quotes on the current line, leaving apostrophes
-- inside words (don't, it's) alone.
function M.toggle_quotes()
	local line = vim.api.nvim_get_current_line()
	local out = {}
	for i = 1, #line do
		local c = line:sub(i, i)
		if c == '"' then
			c = "'"
		elseif c == "'" then
			local apostrophe = line:sub(i - 1, i - 1):match("%w") and line:sub(i + 1, i + 1):match("%w")
			if not apostrophe then
				c = '"'
			end
		end
		out[#out + 1] = c
	end
	vim.api.nvim_set_current_line(table.concat(out))
end

-- Trim trailing whitespace in the whole file, keeping cursor and search history.
-- Note: markdown hard line breaks (two trailing spaces) are removed too.
function M.trim_trailing()
	local view = vim.fn.winsaveview()
	vim.cmd([[keeppatterns %s/\s\+$//e]])
	vim.fn.winrestview(view)
end

local pairs_map = { ["("] = ")", ["["] = "]", ["{"] = "}", ["<"] = ">" }

-- Surround the word under cursor. `right` defaults to the matching bracket
-- for ( [ { <, otherwise to `left` itself (so `**`, `_`, `` ` `` work).
function M.surround(left, right)
	left = left or "("
	right = right or pairs_map[left] or left
	local line = vim.api.nvim_get_current_line()
	local col = vim.api.nvim_win_get_cursor(0)[2] + 1
	local word = "[%w_'\128-\255]"
	if not line:sub(col, col):match(word) then
		return
	end
	local s, e = col, col
	while s > 1 and line:sub(s - 1, s - 1):match(word) do
		s = s - 1
	end
	while e < #line and line:sub(e + 1, e + 1):match(word) do
		e = e + 1
	end
	vim.api.nvim_set_current_line(line:sub(1, s - 1) .. left .. line:sub(s, e) .. right .. line:sub(e + 1))
end

-- Adding table to markdown docs, the easy way.
-- Caution. This only works for markdown docs.
local function make_cell(width)
	return string.rep(" ", width)
end

local function make_row(cols, width)
	local cells = {}
	for _ = 1, cols do
		table.insert(cells, make_cell(width))
	end
	return "| " .. table.concat(cells, " | ") .. " |"
end

local function make_separator(cols, width)
	local cells = {}
	for _ = 1, cols do
		table.insert(cells, string.rep("-", width))
	end
	return "| " .. table.concat(cells, " | ") .. " |"
end

function M.insert_table(cols, rows, headers, width)
	cols = tonumber(cols) or 3
	rows = tonumber(rows) or 3
	width = tonumber(width) or 6
	headers = headers == true or headers == "true" or headers == "1" or headers == "yes" or headers == "y"

	local lines = {}

	if headers then
		table.insert(lines, make_row(cols, width)) -- header row
		table.insert(lines, make_separator(cols, width)) -- separator
	end

	for _ = 1, rows do
		table.insert(lines, make_row(cols, width))
	end

	vim.api.nvim_put(lines, "l", true, true)
end

return M
