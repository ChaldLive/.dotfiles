-- writing.lua — prose layer: spelling/synonym pickers + the <leader>m "prose" group.
-- Everything is buffer-local on prose filetypes, except the spell-language
-- switches and the visual Markdown wrapper. Native keys (]s, [s, gi, ip, is, z=) are left untouched.
-- LazyVim itself already turns on spell + wrap for these filetypes.

local M = {}

local prose_ft = { "markdown", "text", "gitcommit" }

-- word chars incl. UTF-8 bytes, so Danish æ/ø/å don't split words
local word_char = "[%w'\128-\255]"

local function get_word_bounds()
  local _, col0 = unpack(vim.api.nvim_win_get_cursor(0))
  local line = vim.api.nvim_get_current_line()
  local col = col0 + 1
  local start_col = col
  while start_col > 1 and line:sub(start_col - 1, start_col - 1):match(word_char) do
    start_col = start_col - 1
  end
  local end_col = col
  while end_col <= #line and line:sub(end_col, end_col):match(word_char) do
    end_col = end_col + 1
  end
  return start_col, end_col - 1, line
end

local function replace_word_under_cursor(new_word)
  local start_col, end_col, line = get_word_bounds()
  vim.api.nvim_set_current_line(line:sub(1, start_col - 1) .. new_word .. line:sub(end_col + 1))
end

local function pick_replacement(items, prompt)
  local pos = vim.api.nvim_win_get_cursor(0)
  vim.ui.select(items, { prompt = prompt }, function(choice)
    if choice then
      vim.schedule(function()
        vim.api.nvim_win_set_cursor(0, pos)
        replace_word_under_cursor(choice)
      end)
    end
  end)
end

-- Fix the misspelled word under the cursor, or jump to the next one first.
function M.spelling_picker()
  local word = vim.fn.expand("<cword>")
  if word == "" or vim.fn.spellbadword(word)[1] == "" then
    vim.cmd("normal! ]s")
    word = vim.fn.expand("<cword>")
  end
  if word == "" or vim.fn.spellbadword(word)[1] == "" then
    return vim.notify("No misspelled words found", vim.log.levels.INFO)
  end
  local suggestions = vim.fn.spellsuggest(word)
  if #suggestions == 0 then
    return vim.notify("No suggestions for " .. word, vim.log.levels.INFO)
  end
  pick_replacement(suggestions, "Spelling: " .. word)
end

-- English synonyms via datamuse.com (needs network; English only).
function M.synonym_picker()
  local word = vim.fn.expand("<cword>")
  if word == "" then return end
  local json = vim.fn.system({ "curl", "-s", "--max-time", "5", "https://api.datamuse.com/words?rel_syn=" .. word })
  local ok, results = pcall(vim.json.decode, json)
  if not ok or type(results) ~= "table" or #results == 0 then
    return vim.notify("No synonyms for " .. word, vim.log.levels.INFO)
  end
  pick_replacement(vim.tbl_map(function(item) return item.word end, results), "Synonyms: " .. word)
end

local function set_spelllang(lang)
  return function()
    vim.opt_local.spell = true
    vim.opt_local.spelllang = lang
    vim.notify("Spell language: " .. lang)
  end
end

local function buffer_maps(buf)
  local prose = require("personal.macros.prose")

  -- Native gq (reflow to 'textwidth', or 79 when unset) instead of LazyVim's
  -- formatexpr, which routes gq to prettier. Whole-file formatting via
  -- <leader>cf still goes through prettier.
  vim.bo[buf].formatexpr = ""

  local function map(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = desc })
  end

  map("<leader>ms", M.spelling_picker, "Spelling suggestions")
  map("<leader>my", M.synonym_picker, "Synonyms")
  map("<leader>mr", function()
    vim.ui.input({ prompt = "Reflow width: ", default = "80" }, function(w)
      if w then prose.reflow(w) end
    end)
  end, "Reflow paragraph")
  map("<leader>mq", prose.toggle_quotes, "Toggle quotes on line")
  map("<leader>mx", prose.trim_trailing, "Trim trailing whitespace")
  map("<leader>mw", function()
    vim.ui.input({ prompt = "Wrap word with: ", default = "**" }, function(s)
      if s and s ~= "" then prose.surround(s) end
    end)
  end, "Wrap word")

  if vim.bo[buf].filetype == "markdown" then
    map("<leader>mt", function()
      vim.ui.input({ prompt = "Table: cols rows header(y/n): ", default = "3 3 y" }, function(s)
        if s then prose.insert_table(unpack(vim.split(vim.trim(s), "%s+"))) end
      end)
    end, "Insert table")
    map("<leader>mp", "<cmd>Glow<cr>", "Preview (Glow)")
    map("<leader>mP", "<cmd>PeekOpen<cr>", "Preview (Peek)")
  end
end

function M.setup()
  vim.keymap.set("x", "<leader>mb", 'c***<C-r>"***<Esc>', {
    desc = "Markdown bold italic",
  })

  vim.keymap.set("n", "<leader>md", set_spelllang("da"), { desc = "Spell: Danish" })
  vim.keymap.set("n", "<leader>me", set_spelllang("en"), { desc = "Spell: English" })

  local ok, wk = pcall(require, "which-key")
  if ok then
    wk.add({ { "<leader>m", group = "prose", icon = "󰗚" } })
  end

  vim.api.nvim_create_autocmd("FileType", {
    group = vim.api.nvim_create_augroup("prose_layer", { clear = true }),
    pattern = prose_ft,
    callback = function(ev) buffer_maps(ev.buf) end,
  })

  -- buffers opened before this ran (autocmds load on VeryLazy)
  for _, buf in ipairs(vim.api.nvim_list_bufs()) do
    if vim.api.nvim_buf_is_loaded(buf) and vim.tbl_contains(prose_ft, vim.bo[buf].filetype) then
      buffer_maps(buf)
    end
  end
end

return M
