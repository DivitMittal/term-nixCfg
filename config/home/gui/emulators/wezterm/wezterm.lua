local wezterm = require "wezterm"
local config = wezterm.config_builder()

require "options"(wezterm, config)
require "binds"(wezterm, config)
local is_windows = os.getenv("OS") == "Windows_NT"

-- The Scoop build on L2 could not load these plugins. Keep the shared
-- options and bindings, and use the built-in tab bar on Windows for now.
if not is_windows then
  require "smartSplits"(wezterm, config)
  require "tabline"(wezterm, config)
end

-- Windows WezTerm otherwise starts cmd.exe. Scoop installs pwsh on PATH.
if is_windows then
  config.default_prog = { "pwsh.exe", "-NoLogo" }
end

return config
