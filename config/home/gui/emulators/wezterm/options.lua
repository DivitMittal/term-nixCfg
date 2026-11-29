return function(wezterm, config)
  config.term = "wezterm"
  config.enable_kitty_graphics = true

  -- Only native Windows can start a local WSL session.
  if wezterm.target_triple:find("windows", 1, true) then
    config.wsl_domains = {
      {
        name = "WSL",
        username = "vanee",
      },
    }
    config.default_domain = "WSL"
  end

  -- Connect to L2 when it is booted into Windows.
  config.ssh_domains = {
    {
      name = "L2W",
      host_address = "192.168.2.6",
      username = "vanee",
    },
  }

  -- font
  config.font = wezterm.font "CaskaydiaCove Nerd Font Mono"
  config.font_size = 20
  config.adjust_window_size_when_changing_font_size = false
  config.custom_block_glyphs = false
  config.harfbuzz_features = {
    "calt=1",
    "clig=1",
    "liga=1",
  }

  -- Default domain: L2W WSL (new tabs/panes go straight to NixOS-WSL).
  config.default_domain = "WSL"

  -- WSL domain: local WSL2 NixOS distro on this MacBook.
  config.wsl_domains = {
    {
      name = "WSL",
      username = "vanee",
    },
  }

  -- SSH domain: L2W when this MacBook is in Windows boot.
  config.ssh_domains = {
    {
      name = "L2W",
      host_address = "192.168.2.6",
      username = "vanee",
    },
  }

  -- appearance
  config.window_close_confirmation = "AlwaysPrompt"
  -- Color scheme is rendered into $XDG_CONFIG_HOME/wezterm/colors/cyberpunk.toml
  -- by config/home/gui/wezterm.nix (consuming the base16Scheme from
  -- infra-nixCfg/lib/palette.nix).
  config.color_scheme = "cyberpunk"
  config.default_cursor_style = "SteadyBar"
  config.initial_cols = 100
  config.initial_rows = 40
  config.window_padding = {
    left = 0,
    right = 0,
    top = 0,
    bottom = 0,
  }
  config.native_macos_fullscreen_mode = false
  -- Matches stylix.opacity.terminal in infra-nixCfg/lib/palette.nix.
  config.window_background_opacity = 0.85
  config.window_decorations = "RESIZE"
  config.enable_scroll_bar = false

  -- hyperlink
  config.hyperlink_rules = {
    {
      regex = "\\b\\w+://[\\w.-]+\\.[a-z]{2,15}\\S*\\b",
      format = "$0",
    },
    {
      regex = [[\b\w+@[\w-]+(\.[\w-]+)+\b]],
      format = "mailto:$0",
    },
    {
      regex = [[\bfile://\S*\b]],
      format = "$0",
    },
    {
      regex = [[\b\w+://(?:[\d]{1,3}\.){3}[\d]{1,3}\S*\b]],
      format = "$0",
    },
    {
      regex = [[["]?([\w\d]{1}[-\w\d]+)(/){1}([-\w\d\.]+)["]?]],
      format = "https://www.github.com/$1/$3",
    },
  }
end
