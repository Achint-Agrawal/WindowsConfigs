local root = assert(vim.env.NVIM_WSL_TEST_DIR, "Set NVIM_WSL_TEST_DIR to a fresh temporary directory")

local function check_clipboard()
  local clipboard = vim.g.clipboard
  assert(clipboard.name == "WslClipboard" and clipboard.cache_enabled == 0)
  assert(vim.deep_equal(clipboard.copy["+"], clipboard.copy["*"]))
  assert(vim.deep_equal(clipboard.paste["+"], clipboard.paste["*"]))

  local copy = clipboard.copy["+"]
  local pipeline = vim.split(copy[5], " | ", { plain = true })
  assert(#pipeline == 2 and pipeline[2] == "/mnt/c/Windows/System32/clip.exe")
  local converted = vim
    .system({ copy[1], copy[2], copy[3], copy[4], pipeline[1] }, { stdin = "A" .. vim.fn.nr2char(0x03bb) .. "\n" })
    :wait()
  assert(converted.code == 0 and converted.stdout == "A\0\187\3\n\0", converted.stderr)

  local paste = clipboard.paste["+"]
  local command, count = paste[5]:gsub("%(Get%-Clipboard %-Raw%)", '("A`r`n" + [char]0x03BB)')
  assert(count == 1 and not command:lower():find("get-clipboard", 1, true))
  paste[5] = command
  local decoded = vim.system(paste):wait()
  assert(decoded.code == 0 and decoded.stdout == "A\n" .. vim.fn.nr2char(0x03bb), decoded.stderr)
end

local function check_refresh()
  local path = vim.fs.joinpath(root, "external.txt")
  vim.fn.writefile({ "before" }, path)
  vim.cmd.edit(vim.fn.fnameescape(path))
  local function replace(line)
    vim.fn.writefile({ line }, path)
    local stat = assert(vim.uv.fs_stat(path))
    assert(vim.uv.fs_utime(path, stat.atime.sec, stat.mtime.sec + 5))
  end

  replace("changed")
  assert(
    vim.wait(3500, function()
      return vim.api.nvim_get_current_line() == "changed"
    end, 50),
    "The idle refresh timer did not reload an external change"
  )

  vim.api.nvim_set_current_line("unsaved")
  replace("changed again")
  vim.api.nvim_exec_autocmds("FocusGained", { group = "external_file_refresh" })
  assert(vim.bo.modified and vim.api.nvim_get_current_line() == "unsaved", "Refresh overwrote an unsaved change")
end

local function check_tmux()
  require("lazy").load({ plugins = { "sidekick.nvim" } })
  local session = require("sidekick.cli.session")
  session.sessions = function()
    return { { backend = "tmux", tool = { name = "copilot" }, tmux_pane_id = "%9", cwd = root } }
  end
  local refs = {}
  local system = vim.system
  vim.system = function(cmd, opts, ...)
    if cmd[1] ~= "tmux" then
      return system(cmd, opts, ...)
    end
    if cmd[2] == "load-buffer" then
      refs[#refs + 1] = opts.stdin
    elseif cmd[2] == "paste-buffer" then
      assert(cmd[#cmd] == "%9")
    end
    return {
      wait = function()
        return { code = 0, stdout = "" }
      end,
    }
  end

  local fixture = vim.fs.joinpath(root, "selection.txt")
  vim.fn.writefile({ "one", "two", "three" }, fixture)
  vim.cmd.edit(vim.fn.fnameescape(fixture))
  local normal = vim.fn.maparg("<leader>ac", "n", false, true)
  local visual = vim.fn.maparg("<leader>ac", "x", false, true)
  normal.callback()
  vim.cmd("normal! ggVj")
  visual.callback()
  vim.system = system
  assert(vim.deep_equal(refs, { "@selection.txt ", "@selection.txt:1-2 " }), vim.inspect(refs))
end

local function run()
  assert(vim.fn.has("wsl") == 1, "Run this check in WSL")
  assert(not vim.uv.fs_stat(root), "Use a fresh test directory")
  assert(vim.fn.mkdir(root, "p") == 1, "Could not create the test directory")
  require("lazyvim.config").load("autocmds")
  check_clipboard()
  check_tmux()
  check_refresh()
end

vim.api.nvim_create_autocmd("VimEnter", {
  once = true,
  callback = function()
    vim.schedule(function()
      local ok, err = xpcall(run, debug.traceback)
      print(ok and "PASS: WSL clipboard encoding, tmux shortcuts and external file refresh" or err)
      vim.cmd(ok and "qa!" or "cquit")
    end)
  end,
})
