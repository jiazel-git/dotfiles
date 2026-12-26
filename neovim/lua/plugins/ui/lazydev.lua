local lazydev_opts = {}

lazydev_opts.library = {
    { path = "${3rd}/luv/library", words = { "vim%.uv" } },
}

return {
    "folke/lazydev.nvim",
    ft = "lua",
    opts = lazydev_opts,
}
