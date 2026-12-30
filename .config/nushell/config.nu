use std/dirs
$env.STARSHIP_CONFIG = $"($env.HOME)/.config/starship/starship.toml"
source starship.nu
source theme.nu
source ll_alias.nu
source column_picker.nu
$env.config.show_banner = false
$env.config.buffer_editor = 'nvim'
$env.config.table.mode = 'markdown'
$env.config.hooks.display_output = {||
    if (term size).columns >= 100 {
        table --icons --expand
    } else {
        table --icons --width (term size).columns --expand
    }
}
#alias ll = ls -alsm
