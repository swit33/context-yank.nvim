# Setup:

```lua
{
	"swit33/context-yank.nvim",
	keys = {
		{
			"<leader>yc",
			function()
				require("context-yank").yank_with_context(false)
			end,
			desc = "Yank with context",
			mode = "n",
			silent = true,
		},
		{
			"<leader>yc",
			":<C-u>lua require('context-yank').yank_with_context(true)<CR>",
			desc = "Yank with context",
			mode = "x",
			silent = true,
		},
		{
			"<leader>ys",
			function()
				require("context-yank").send_with_context(false)
			end,
			desc = "Send with context to herdr",
			mode = "n",
			silent = true,
		},
		{
			"<leader>ys",
			":<C-u>lua require('context-yank').send_with_context(true)<CR>",
			desc = "Send with context to herdr",
			mode = "x",
			silent = true,
		},
	},
}
```

# herdr send

`send_with_context` sends the same `# From:` block straight into a herdr agent
pane (`herdr pane send-text`, no Enter). The pane is picked once per nvim
session via `vim.ui.select` and cached; later sends go to it directly.

- `require("context-yank").send_with_context(false)` — current line
- `require("context-yank").send_with_context(true)` — last visual selection
- `require("context-yank").send_with_context(true, true)` — re-pick a pane
- `require("context-yank").reset_target()` — forget the cached pane

Only works when nvim runs inside herdr (`$HERDR_PANE_ID` set).

# Output:

```markdown
# From: lua/plugins/text_manipulation/yank-with-context.lua 1-21
```lua
return {
    "swit33/context-yank.nvim",
    keys = {
        {
            "<leader>yc",
            function()
                require("context-yank").yank_with_context(false)
            end,
            desc = "Yank with context",
            mode = "n",
            silent = true,
        },
        {
            "<leader>yc",
            ":<C-u>lua require('context-yank').yank_with_context(true)<CR>",
            desc = "Yank with context",
            mode = "x",
            silent = true,
        },
    },
}
```
```

