local opts = {}

opts.modes = { insert = true, command = true, terminal = false }
opts.skip_next = [=[[%w%%%'%[%"%.%`%$]]=]
opts.skip_ts = { "string" }
opts.skip_unbalanced = true
opts.markdown = true

return {
    "echasnovski/mini.pairs",
    event = "VeryLazy",
    opts = opts,
    config = function(_, opts)
        require("mini.pairs").setup(opts)
    end,
}
