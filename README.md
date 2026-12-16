# opencode attribution

An opencode v2 plugin that appends trailers
to every commit the opencode agent makes with `git commit`:

```
chore(release): bump version to 0.1.0

Assisted-By: OpenCode
```

Commits you make yourself, in opencode or not, stay unchanged.

## Install

Needs opencode 2 on macOS or Linux, and git 2.32 or newer.

1.  Copy the `attribution` folder anywhere
    except an auto-loaded `.opencode/plugins/` folder.
1.  Add it to `opencode.json`:

    ```json
    {
      "plugins": [
        {
          "package": "/absolute/path/to/attribution",
          "options": {"trailers": ["Assisted-By: OpenCode"]}
        }
      ]
    }
    ```

Each trailer is `Token: value`.
If the configuration is invalid or git is too old,
the plugin does not load
and `opencode.log`, in the `log` folder of `opencode debug paths`,
holds the reason.

## Limitations

*   Only `git commit` gets trailers.
    A merge, revert or cherry-pick finished with `git commit` gets them;
    one finished with `--continue` does not.
*   A repository hook may add lines after the trailers.
*   Git run by absolute path, such as `/usr/bin/git`, is not covered.
*   Shell startup files that run for `$SHELL -c`,
    such as zsh `~/.zshenv` or bash `$BASH_ENV`,
    must not put another git first on `PATH`.
