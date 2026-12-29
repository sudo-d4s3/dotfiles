def ll [...paths: path] {
    let targets = if ($paths | is-empty) {
        ["."]
    } else {
        $paths
    }

    ls --all --long ...$targets
    | each { |entry|
        let status = if $entry.name =~ '\.git$' {
            gstat --no-tag ($entry.name | path dirname)
        } else if $entry.type == dir and (
            ($entry.name | path join ".git" | path exists)
        ) {
            gstat --no-tag $entry.name
        } else {
            null
        }

        let git = if $status == null or $status.repo_name == "no_repository" {
            {
                branch: null
                state: null
                staged: null
                modified: null
                untracked: null
            }
        } else {
            {
                branch: $status.branch
                state: $status.state
                staged: (
                    $status.idx_added_staged +
                    $status.idx_modified_staged
                )
                modified: $status.wt_modified
                untracked: $status.wt_untracked
            }
        }

        $entry | insert git $git
    }
}
