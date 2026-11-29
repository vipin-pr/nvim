return {
    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-tree/nvim-web-devicons",
            "MunifTanjim/nui.nvim",
        },
        cmd = "Neotree",

        init = function()
            vim.api.nvim_create_autocmd("BufEnter", {
                callback = function(args)
                    local file = vim.api.nvim_buf_get_name(args.buf)

                    if file == "" then
                        return
                    end

                    local dir = vim.fn.fnamemodify(file, ":p:h")

                    if vim.fn.isdirectory(dir) == 1 then
                        vim.cmd.lcd(vim.fn.fnameescape(dir))
                    end
                end,
            })
        end,

        opts = {
            filesystem = {
                bind_to_cwd = false,

                hijack_netrw_behavior = "open_default",

                follow_current_file = {
                    enabled = true,
                },

                use_libuv_file_watcher = true,

                filtered_items = {
                    visible = true,
                    hide_dotfiles = false,
                    hide_gitignored = false,
                },

                window = {
                    mappings = {
                        ["<RightMouse>"] = function(state)
                            local commands = require("neo-tree.sources.filesystem.commands")

                            vim.ui.select({
                                "Copy",
                                "Cut",
                                "Paste",
                                "Rename",
                                "Delete",
                            }, {
                                prompt = "File actions",
                            }, function(choice)
                                if not choice then
                                    return
                                end

                                local actions = {
                                    Copy = commands.copy_to_clipboard,
                                    Cut = commands.cut_to_clipboard,
                                    Paste = commands.paste_from_clipboard,
                                    Rename = commands.rename,
                                    Delete = commands.delete,
                                }

                                actions[choice](state)
                            end)
                        end,
                    },
                },
            },
        },
    },
}