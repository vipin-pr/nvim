-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua
-- Add any additional keymaps here

-- Use jj to exit Insert mode
vim.keymap.set("i", "jj", "<Esc>", {
  desc = "Exit Insert mode",
})

-- Ctrl+Backspace - Delete word backward
vim.keymap.set("i", "<C-BS>", "<C-w>", { desc = "Delete word backward" })

-- Auto-indent lines with Tab (Emacs-style)
vim.keymap.set("n", "<Tab>", "==", { desc = "Auto-indent current line" })
vim.keymap.set("v", "<Tab>", "=", { desc = "Auto-indent selected lines" })

vim.keymap.set("n", "<leader>E", "<cmd>Neotree toggle<cr>", {
  desc = "Toggle Neo-tree",
})

vim.keymap.set("n", "<leader>e", function()
  vim.cmd("Neotree position=current toggle")
end, { desc = "Toggle full-window file explorer" })

vim.keymap.set("n", "<leader>ld", function()
  require("trouble").toggle({
    mode = "diagnostics",
    win = {
      type = "split",
      position = "bottom",
      size = 10,
    },
  })
end, { desc = "Diagnostics (Trouble)" })

-- Toggle terminal
vim.keymap.set({ "n", "t" }, "<C-t>", function()
  Snacks.terminal.toggle()
end, { desc = "Toggle Terminal" })

vim.keymap.set("t", "<Esc>", "<C-\\><C-n>", {
  desc = "Terminal Normal Mode",
})

-- Interactive Change/Undo History Picker
vim.keymap.set("n", "<leader>h", function()
  Snacks.picker.undo({
    focus = "list",
    enter = true,
    layout = {
      preset = "default",
      hidden = {},
    },
  })
end, { desc = "Change History" })

-- Marks Menu
vim.keymap.set("n", "<leader>m", "", { desc = "Marks" })

-- Jump to Mark - gm<mark>
vim.keymap.set("n", "gm", function()
  local mark = vim.fn.getcharstr()
  if mark == "" then
    return
  end
  vim.cmd("normal! `" .. mark)
end, { desc = "Jump to Mark" })

-- list marks
vim.keymap.set("n", "<leader>mm", function()
  Snacks.picker.marks()
end, { desc = "Browse Marks" })

-- Delete Mark - <leader>md<mark>
vim.keymap.set("n", "<leader>md", function()
  local mark = vim.fn.getcharstr()

  if mark == "" then
    return
  end

  local success

  if mark:match("^[a-z]$") then
    success = vim.api.nvim_buf_del_mark(0, mark)
  elseif mark:match("^[A-Z0-9]$") then
    success = vim.api.nvim_del_mark(mark)
  else
    vim.notify("Invalid mark: " .. mark, vim.log.levels.WARN)
    return
  end

  if success then
    vim.notify("Deleted mark: " .. mark, vim.log.levels.INFO)
  else
    vim.notify("Mark not found: " .. mark, vim.log.levels.WARN)
  end
end, { desc = "Delete Mark" })

vim.keymap.set("n", "<leader>mD", function()
  vim.cmd("delmarks!")
  vim.notify("All marks deleted", vim.log.levels.INFO)
end, { desc = "Delete All Marks" })

-- Execute shell command in a terminal buffer
vim.keymap.set("n", "<leader>S", function()
    local command = vim.fn.input("Shell command: ", "", "shellcmdline")

    if command == "" then
        return
    end

    vim.cmd("botright 15new")

    local buf = vim.api.nvim_get_current_buf()

    vim.fn.termopen(command, {
        on_exit = function()
            vim.schedule(function()
                if vim.api.nvim_buf_is_valid(buf) then
                    vim.api.nvim_buf_set_keymap(buf, "n", "q", "<cmd>bwipeout!<CR>", {
                        noremap = true,
                        silent = true,
                    })

                    vim.api.nvim_set_current_buf(buf)
                    vim.cmd("stopinsert")
                end
            end)
        end,
    })

    vim.cmd("stopinsert")
end, { desc = "Execute shell command" })

vim.keymap.set("n", "<M-c>", function()
    Snacks.picker.commands()
end, { desc = "Commands" })

vim.keymap.set("n", "<leader>um", "<cmd>RenderMarkdown toggle<cr>", {
    desc = "Toggle Markdown Rendering",
})

vim.keymap.set("n", "<leader>mc", function()
  vim.api.nvim_buf_clear_namespace(
    0,
    vim.api.nvim_create_namespace("nvim.multicursor"),
    0,
    -1
  )
end, { desc = "Clear multiple cursors" })

-- Temporary mark with visual highlight (split/window aware)
--
-- Ctrl + Space: Save current position with red highlight.
-- Space + j:    Toggle between temporary mark and previous cursor position.
-- Ctrl + Space: Return to saved position (in its original window) and clear the mark.

local ns = vim.api.nvim_create_namespace("temporary_mark")

vim.api.nvim_set_hl(0, "TemporaryMark", {
    fg = "#ffffff",
    bg = "#cc3333",
    bold = true,
})

local active = false
local mark = "Z"
local mark_buf = nil
local mark_win = nil
local highlight_id = nil
local jump_back_pos = nil

-- Decide which window should receive focus for the mark
local function find_mark_win()
    -- 1. Original window, if it still shows the marked buffer
    if mark_win and vim.api.nvim_win_is_valid(mark_win)
        and vim.api.nvim_win_get_buf(mark_win) == mark_buf then
        return mark_win
    end

    -- 2. Any window in this tab showing the marked buffer
    for _, w in ipairs(vim.api.nvim_tabpage_list_wins(0)) do
        if vim.api.nvim_win_get_buf(w) == mark_buf then
            return w
        end
    end

    -- 3. Original window even though it shows something else now
    if mark_win and vim.api.nvim_win_is_valid(mark_win) then
        return mark_win
    end

    -- 4. Give up: use the current window
    return vim.api.nvim_get_current_win()
end

-- Focus the right window and put the cursor on the mark
local function goto_mark()
    local pos = vim.fn.getpos("'" .. mark)
    if pos[1] == 0 then
        return false
    end

    local win = find_mark_win()
    vim.api.nvim_set_current_win(win)

    if vim.api.nvim_win_get_buf(win) ~= mark_buf
        and vim.api.nvim_buf_is_valid(mark_buf) then
        vim.api.nvim_win_set_buf(win, mark_buf)
    end

    pcall(vim.api.nvim_win_set_cursor, win, { pos[2], pos[3] - 1 })
    return true
end

local function clear_mark()
    if mark_buf and vim.api.nvim_buf_is_valid(mark_buf)
        and highlight_id then
        vim.api.nvim_buf_del_extmark(mark_buf, ns, highlight_id)
    end

    vim.cmd("delmarks " .. mark)

    active = false
    mark_buf = nil
    mark_win = nil
    highlight_id = nil
    jump_back_pos = nil
end

-- Briefly select the current line (Shift+V, pause, Shift+V)
local function flash_line()
    vim.cmd("normal! V")
    vim.cmd("redraw")
    vim.wait(150) -- duration in ms
    vim.cmd("normal! V")
end

local function temporary_mark()
    if active then
        goto_mark()
        clear_mark()

        vim.api.nvim_echo(
            { { "Returned to saved position", "None" } },
            false,
            {}
        )
        return
    end

    flash_line()

    -- Set global mark Z
    vim.cmd("normal! m" .. mark)

    mark_buf = vim.api.nvim_get_current_buf()
    mark_win = vim.api.nvim_get_current_win()

    -- Get cursor position
    local pos = vim.api.nvim_win_get_cursor(0)
    local row = pos[1] - 1
    local col = pos[2]

    local line = vim.api.nvim_buf_get_lines(
        mark_buf, row, row + 1, false
    )[1] or ""

    -- Highlight character under cursor
    local opts

    if col < #line then
        opts = {
            end_row = row,
            end_col = col + 1,
            hl_group = "TemporaryMark",
        }
    else
        opts = {
            virt_text = { { "▏", "TemporaryMark" } },
            virt_text_pos = "overlay",
        }
    end

    highlight_id = vim.api.nvim_buf_set_extmark(
        mark_buf, ns, row, col, opts
    )

    active = true
    jump_back_pos = nil

    vim.api.nvim_echo(
        { { "Temporary mark Z set", "None" } },
        false,
        {}
    )
end

-- Space + j: Toggle between temporary mark and previous position
local function jump_between_positions()
    if not active then
        vim.api.nvim_echo(
            { { "No temporary mark is active", "WarningMsg" } },
            false,
            {}
        )
        return
    end

    local mark_pos = vim.fn.getpos("'" .. mark)

    if mark_pos[1] == 0 then
        return
    end

    local current_win = vim.api.nvim_get_current_win()
    local current_pos = vim.api.nvim_win_get_cursor(current_win)

    -- Are we sitting on the mark (in the window that owns it)?
    local at_mark = current_win == find_mark_win()
        and vim.api.nvim_win_get_buf(current_win) == mark_buf
        and current_pos[1] == mark_pos[2]
        and current_pos[2] == mark_pos[3] - 1

    if at_mark then
        -- Return to previous window and cursor position
        if jump_back_pos then
            local win = jump_back_pos.win

            if vim.api.nvim_win_is_valid(win) then
                vim.api.nvim_set_current_win(win)

                if vim.api.nvim_win_get_buf(win) ~= jump_back_pos.buf
                    and vim.api.nvim_buf_is_valid(jump_back_pos.buf) then
                    vim.api.nvim_win_set_buf(win, jump_back_pos.buf)
                end

                pcall(vim.api.nvim_win_set_cursor, win, jump_back_pos.pos)
            end

            jump_back_pos = nil
        end

        return
    end

    -- Remember where we came from (window + buffer + cursor)
    jump_back_pos = {
        win = current_win,
        buf = vim.api.nvim_get_current_buf(),
        pos = current_pos,
    }

    goto_mark()
end

-- Keybindings
vim.keymap.set("n", "<C-Space>", temporary_mark, {
    desc = "Set/return to temporary mark",
})

vim.keymap.set("n", "<Space>j", jump_between_positions, {
    desc = "Jump between temporary mark and previous position",
})