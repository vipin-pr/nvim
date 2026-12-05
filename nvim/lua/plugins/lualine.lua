return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    local fg = "#d1c7c5"

    local function mode()
      local m = vim.api.nvim_get_mode().mode

      local modes = {
        n = "N",
        i = "I",
        v = "V",
        V = "V",
        ["\22"] = "V",
        c = "C",
        R = "R",
        t = "T",
        s = "S",
        S = "S",
      }

      return modes[m] or m:upper()
    end

    local function buffer_state()
      if vim.bo.readonly then
        return "%%%%"
      elseif vim.bo.modified then
        return "**"
      end

      return "--"
    end

    local function lsp()
      local clients = vim.lsp.get_clients({ bufnr = 0 })
      local names = {}

      for _, client in ipairs(clients) do
        if not vim.tbl_contains(names, client.name) then
          table.insert(names, client.name)
        end
      end

      return table.concat(names, ", ")
    end

    local function filetype()
      local ft = vim.bo.filetype

      if ft == "" then
        return ""
      end

      return ft:gsub("^%l", string.upper)
    end

    local function cursor_position()
      return string.format("(%d:%d)", vim.fn.line("."), vim.fn.col("."))
    end

    opts.options = {
      theme = {
        normal = {
          a = { fg = fg, bg = "NONE", gui = "NONE" },
          b = { fg = fg, bg = "NONE", gui = "NONE" },
          c = { fg = fg, bg = "NONE", gui = "NONE" },
        },
        insert = {
          a = { fg = fg, bg = "NONE", gui = "NONE" },
          b = { fg = fg, bg = "NONE", gui = "NONE" },
          c = { fg = fg, bg = "NONE", gui = "NONE" },
        },
        visual = {
          a = { fg = fg, bg = "NONE", gui = "NONE" },
          b = { fg = fg, bg = "NONE", gui = "NONE" },
          c = { fg = fg, bg = "NONE", gui = "NONE" },
        },
        command = {
          a = { fg = fg, bg = "NONE", gui = "NONE" },
          b = { fg = fg, bg = "NONE", gui = "NONE" },
          c = { fg = fg, bg = "NONE", gui = "NONE" },
        },
        replace = {
          a = { fg = fg, bg = "NONE", gui = "NONE" },
          b = { fg = fg, bg = "NONE", gui = "NONE" },
          c = { fg = fg, bg = "NONE", gui = "NONE" },
        },
        inactive = {
          a = { fg = fg, bg = "NONE", gui = "NONE" },
          b = { fg = fg, bg = "NONE", gui = "NONE" },
          c = { fg = fg, bg = "NONE", gui = "NONE" },
        },
      },

      globalstatus = true,
      component_separators = "",
      section_separators = "",
    }

    -- Everything aligned from left to right
    opts.sections = {
      lualine_a = {
        { mode },
        {
          "filename",
          path = 0,
          symbols = {
            modified = "",
            readonly = "",
          },
        },
        { buffer_state },
        { "progress" },
        { cursor_position },
        { filetype },
        { lsp },
        { "encoding" },
        { "diagnostics" },
      },

      lualine_b = {},
      lualine_c = {},
      lualine_x = {},
      lualine_y = {},
      lualine_z = {},
    }

    opts.inactive_sections = {
      lualine_a = {
        {
          "filename",
          path = 0,
        },
        { buffer_state },
        { "progress" },
        { cursor_position },
        { filetype },
        { lsp },
        { "encoding" },
        { "diagnostics" },
      },

      lualine_b = {},
      lualine_c = {},
      lualine_x = {},
      lualine_y = {},
      lualine_z = {},
    }
  end,
}