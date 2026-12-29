use std/dirs
source theme.nu
source ll_alias.nu
source column_picker.nu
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
