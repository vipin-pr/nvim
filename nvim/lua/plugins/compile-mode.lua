return {
  "ej-shafran/compile-mode.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
  },
  keys = {
    { "<leader>C", "<cmd>Compile<CR>", desc = "Compile project" },
  },
  init = function()
    vim.g.compile_mode = {
      default_command = "",
      input_word_completion = true,
      bang_expansion = true,
    }

    vim.api.nvim_create_autocmd("FileType", {
      pattern = "compilation",
      callback = function(event)
        vim.schedule(function()
          local win = vim.fn.bufwinid(event.buf)

          if win ~= -1 then
            vim.api.nvim_set_current_win(win)
          end
        end)

        vim.keymap.set("n", "q", function()
          vim.cmd("bd!")
        end, {
          buffer = event.buf,
          silent = true,
          desc = "Kill compilation buffer",
        })
      end,
    })
  end,
}