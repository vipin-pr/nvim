return {
  "nvim-lualine/lualine.nvim",
  opts = function(_, opts)
    local fg = "#d1c7c5"

    vim.api.nvim_set_hl(0, "CompileModeNormal", { fg = fg })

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
        return "%%"
      elseif vim.bo.modified then
        return "**"
      end

      return "--"
    end

    local function file_info()
      local ft = vim.bo.filetype
      local ft_name = ft ~= "" and ft:gsub("^%l", string.upper) or ""

      local clients = vim.lsp.get_clients({ bufnr = 0 })
      local names = {}

      for _, client in ipairs(clients) do
        if not vim.tbl_contains(names, client.name) then
          table.insert(names, client.name)
        end
      end

      local parts = {}

      if ft_name ~= "" then
        table.insert(parts, ft_name)
      end

      if #names > 0 then
        table.insert(parts, table.concat(names, ", "))
      end

      local encoding = vim.bo.fileencoding ~= "" and vim.bo.fileencoding or vim.bo.encoding
      table.insert(parts, encoding)

      return "(" .. table.concat(parts, " ") .. ")"
    end

    local function get_file_info(bufnr)
      local ft = vim.bo[bufnr].filetype
      local ft_name = ft ~= "" and ft:gsub("^%l", string.upper) or ""

      local clients = vim.lsp.get_clients({ bufnr = bufnr })
      local names = {}

      for _, client in ipairs(clients) do
        if not vim.tbl_contains(names, client.name) then
          table.insert(names, client.name)
        end
      end

      local parts = {}

      if ft_name ~= "" then
        table.insert(parts, ft_name)
      end

      if #names > 0 then
        table.insert(parts, table.concat(names, ", "))
      end

      local encoding = vim.bo[bufnr].fileencoding ~= "" and vim.bo[bufnr].fileencoding or vim.bo[bufnr].encoding
      table.insert(parts, encoding)

      return table.concat(parts, " ")
    end

    local function cursor_position()
      return string.format("Top (%d:%d)", vim.fn.line("."), vim.fn.col("."))
    end

    local function git_diff()
      local status = vim.b.gitsigns_status_dict

      if not status then
        return ""
      end

      local added = status.added or 0
      local changed = status.changed or 0
      local removed = status.removed or 0

      if added == 0 and changed == 0 and removed == 0 then
        return ""
      end

      return string.format("(+%d ~%d -%d)", added, changed, removed)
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

      globalstatus = false,
      component_separators = " ",
      section_separators = "",
    }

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
        { file_info },
        { git_diff },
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
        { file_info },
        { git_diff },
      },

      lualine_b = {},
      lualine_c = {},
      lualine_x = {},
      lualine_y = {},
      lualine_z = {},
    }

    local function compile_info()
      local info = require("compile-mode").statusline_info()
      local status_text = "compilation:"

      if info.status then
        if info.status.type == "run" then
          status_text = status_text .. "run"
        else
          local exit_color = info.status.code == 0 and "%#CompileModeInfo#" or "%#CompileModeError#"
          status_text = status_text .. exit_color .. "exit [" .. info.status.code .. "]" .. "%*%#CompileModeNormal#"
        end
      end

      local error_count = "%#CompileModeError#" .. info.counts.error .. "%*%#CompileModeNormal#"
      local warning_count = "%#CompileModeWarning#" .. info.counts.warning .. "%*%#CompileModeNormal#"
      local info_count = "%#CompileModeInfo#" .. info.counts.info .. "%*%#CompileModeNormal#"
      local counts = "[" .. error_count .. " " .. warning_count .. " " .. info_count .. "]"

      local actual_buf = tonumber(vim.g.actual_curbuf)
      local file_part = ""
      if actual_buf and actual_buf ~= 0 then
        file_part = " " .. get_file_info(actual_buf)
      end

      return "%#CompileModeNormal#(" .. status_text .. " " .. counts .. file_part .. ")%*"
    end

    opts.extensions = {
      {
        filetypes = { "compilation" },
        sections = {
          lualine_a = {
            { mode },
            { "filename", path = 0 },
            { buffer_state },
            { "progress" },
            { cursor_position },
            { compile_info },
          },
          lualine_b = {},
          lualine_c = {},
          lualine_x = {},
          lualine_y = {},
          lualine_z = {},
        },
        inactive_sections = {
          lualine_a = {
            { "filename", path = 0 },
            { buffer_state },
            { "progress" },
            { cursor_position },
            { compile_info },
          },
          lualine_b = {},
          lualine_c = {},
          lualine_x = {},
          lualine_y = {},
          lualine_z = {},
        },
      },
    }
  end,
}
