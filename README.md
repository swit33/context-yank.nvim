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
	},
}
```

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

