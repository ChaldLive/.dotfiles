-- ~/.config/nvim/lua/plugins/peek.lua — markdown live preview
return {
	"toppair/peek.nvim",
	build = "deno task --quiet build:fast",
	config = function()
		require("peek").setup({
			theme = "dark", -- or "light"
			app = "webview", -- webkit2gtk is installed; use "browser" as a fallback
		})

		vim.api.nvim_create_user_command("PeekOpen", require("peek").open, {})
		vim.api.nvim_create_user_command("PeekClose", require("peek").close, {})
	end,
	ft = { "markdown" },
}
