return {
  "ej-shafran/compile-mode.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = { "Compile", "Recompile" },
  keys = {
    {
      "<leader>C",
      function()
        local cmd = vim.fn.input("Compile command: ", vim.g.my_last_compile or "", "customlist,v:lua.MyCompileComplete")
        if cmd == "" then return end
        vim.g.my_last_compile = cmd
        vim.cmd("Compile " .. cmd)
      end,
      desc = "Compile (M-x compile style)",
    },
    { "<leader>r", "<cmd>Recompile<CR>", desc = "Recompile" },
  },
  init = function()
    vim.g.compile_mode = {
      default_command = "",
      input_word_completion = false,
      bang_expansion = true,
    }

    -- Tab completion: executables for the first word, files after that
    function _G.MyCompileComplete(arglead, cmdline, _)
      local before = cmdline:sub(1, #cmdline - #arglead)
      local is_first_word = not before:match("%S")
      return vim.fn.getcompletion(arglead, is_first_word and "shellcmd" or "file")
    end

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
        end, { buffer = event.buf, silent = true, desc = "Kill compilation buffer" })
      end,
    })

    vim.api.nvim_create_autocmd("BufEnter", {
      callback = function(event)
        if vim.bo.buftype == "" and vim.bo.filetype ~= "compilation" then
          vim.g.actual_curbuf = event.buf
        end
      end,
    })
  end,
}
