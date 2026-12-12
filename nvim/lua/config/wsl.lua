local M = {}

function M.setup_options()
  vim.g.autoformat = false
  vim.opt.autoread = true

  local copy = {
    "bash",
    "-o",
    "pipefail",
    "-c",
    "iconv -f UTF-8 -t UTF-16LE | /mnt/c/Windows/System32/clip.exe",
  }
  local paste = {
    "/mnt/c/Windows/System32/WindowsPowerShell/v1.0/powershell.exe",
    "-NoProfile",
    "-NonInteractive",
    "-Command",
    '[Console]::OutputEncoding = [System.Text.UTF8Encoding]::new(); [Console]::Out.Write(((Get-Clipboard -Raw) -replace "`r", ""))',
  }
  vim.g.clipboard = {
    name = "WslClipboard",
    copy = { ["+"] = copy, ["*"] = copy },
    paste = { ["+"] = paste, ["*"] = paste },
    cache_enabled = 0,
  }
end

function M.setup_file_refresh()
  local function refresh_files()
    if vim.fn.mode() ~= "n" or vim.fn.getcmdwintype() ~= "" then
      return
    end
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      if
        vim.api.nvim_buf_is_loaded(buf)
        and vim.bo[buf].buftype == ""
        and not vim.bo[buf].modified
        and vim.api.nvim_buf_get_name(buf) ~= ""
      then
        vim.cmd.checktime(buf)
      end
    end
  end

  local group = vim.api.nvim_create_augroup("external_file_refresh", { clear = true })
  vim.api.nvim_create_autocmd({ "BufEnter", "FocusGained", "CursorHold", "TermLeave" }, {
    group = group,
    callback = refresh_files,
  })

  -- A tmux pane switch does not always send a focus event.
  if vim.g.external_file_refresh_timer then
    vim.fn.timer_stop(vim.g.external_file_refresh_timer)
  end
  local timer = vim.fn.timer_start(2000, refresh_files, { ["repeat"] = -1 })
  vim.g.external_file_refresh_timer = timer
  vim.api.nvim_create_autocmd("VimLeavePre", {
    group = group,
    callback = function()
      vim.fn.timer_stop(timer)
    end,
  })
end

return M
