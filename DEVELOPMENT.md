# Development

## End-to-end test

```sh
scripts/e2e.sh
```

It runs one real agent commit with a free model,
set by `MODEL`,
and prints `PASS` or the failed check.

On Linux, in a container:

```sh
docker run --rm -v "$PWD:/src" -w /src node:24-bookworm-slim sh -c \
  'apt-get update -qq && apt-get install -y -qq git ca-certificates > /dev/null &&
   npm install -g -s @opencode/cli@2.2.2 && scripts/e2e.sh'
```

## Debugging

*   `opencode run --standalone --print-logs` prints server logs.
*   In scripts, `opencode run` needs `--auto` and `< /dev/null`,
    or it may wait forever.
