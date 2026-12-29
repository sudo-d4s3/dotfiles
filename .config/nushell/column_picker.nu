# column_picker.nu

# Recursively extract nested column names.
def get-columns [
    data: any
    prefix: string = ""
] {
    let cols = ($data | columns)

    $cols | each { |col|
        let name = if $prefix == "" {
            $col
        } else {
            $"($prefix).($col)"
        }

        let value = ($data | get --optional $col)
        let description = ($value | describe)

        if ($description | str starts-with "record") {
            [
                $name
                ...(get-columns $value $name)
            ]
        } else {
            [$name]
        }
    } | flatten
}

# Build a child-shell script that evaluates the upstream pipeline.
def get-pipeline-columns [pipeline: string] {
    let config = ($nu.default-config-dir | path join "config.nu")

    # This function runs inside the child Nushell.
    let helper = [
        'def get-columns [data: any, prefix: string = ""] {'
        '    let cols = ($data | columns)'
        ''
        '    $cols | reduce --fold [] { |col, acc|'
        '        let name = if $prefix == "" {'
        '            $col'
        '        } else {'
        '            $"($prefix).($col)"'
        '        }'
        ''
        '        let value = ($data | get --optional $col)'
        '        let description = ($value | describe)'
        ''
        '        let children = if ($description | str starts-with "record") {'
        '            get-columns $value $name'
        '        } else {'
        '            [$name]'
        '        }'
        ''
        '        $acc | append $children'
        '    }'
        '}'
    ] | str join "\n"

    let script = (
        $helper +
        "\nlet data = (do { " +
        $pipeline +
        " } | first)\nget-columns $data | to text"
    )

    let result = (
        ^nu --config $config --commands $script
        | complete
    )

    if $result.exit_code != 0 {
        print $result.stderr
        return []
    }

    $result.stdout
    | lines
    | where { |line| $line != "" }
}

# Interactive column picker.
def pick-pipeline-column [] {
    let cursor = (commandline get-cursor)
    let buffer = (commandline)
    let before = ($buffer | str substring ..<$cursor)

    if not ($before =~ '\|\s*select\s*$') {
        return
    }

    let pipeline = (
        $before
        | str replace --regex '\|\s*select\s*$' ''
    )

    let columns = (get-pipeline-columns $pipeline)

    if ($columns | is-empty) {
        return
    }

    let selection = (
        $columns | input list --fuzzy "Select column"
    )

    if $selection != null {
        commandline edit --insert $selection
    }
}

# Alt+C binding.
$env.config.keybindings ++= [{
    name: pipeline_column_picker
    modifier: alt
    keycode: char_c
    mode: [emacs vi_insert]
    event: {
        send: executehostcommand
        cmd: "pick-pipeline-column"
    }
}]
