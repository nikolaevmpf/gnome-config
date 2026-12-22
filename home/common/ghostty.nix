_:
let
  ghosttyConfig = ''
    font-family = JetBrains Mono
    font-size = 14
    background = #000000
    foreground = #e6e6e6
    background-opacity = 1
    window-theme = dark
    window-padding-x = 10
    window-padding-y = 8
    cursor-style = block
    cursor-style-blink = false
    mouse-hide-while-typing = true
    scrollback-limit = 33554432
    # Physical keys keep clipboard shortcuts working in both US and Russian layouts.
    # With no selection, Ctrl+C still reaches the foreground process.
    keybind = performable:ctrl+KeyC=copy_to_clipboard
    keybind = ctrl+KeyV=paste_from_clipboard
    keybind = performable:ctrl+shift+KeyC=copy_to_clipboard
    keybind = ctrl+shift+KeyV=paste_from_clipboard
    keybind = ctrl+shift+m=toggle_mouse_reporting
    confirm-close-surface = true
    window-width = 170
    window-height = 45
  '';
in
{
  xdg.configFile."ghostty/config".text = ghosttyConfig;
}
