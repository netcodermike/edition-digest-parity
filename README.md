# Edition Digest Parity

Compare two synthetic content inventories to distinguish changed files, unchanged files, and digest matches at different paths.

![Output from the bundled sample run](docs/demo.webp)

## Run

Use Bash and awk on Linux or macOS, or Git Bash on Windows.

```sh
bash compare.sh previous.tsv current.tsv
bash compare.sh --changes-only previous.tsv current.tsv
```

Use a `sha256` and `path` TSV with a header. Paths are unique, relative, case-sensitive, and slash-separated. An identical digest is listed as a path change when the unmatched digest occurs once in each edition. Ambiguous duplicate-content records remain separate additions and removals. The listed files are represented entirely by manifest rows.

Run `python check.py` with Python 3.11 or newer to verify the sample and invalid-input behavior.

Use `--changes-only` to omit unchanged paths while keeping the same TSV columns. Git Bash accepts relative paths, `/c/...` paths, and native drive paths such as `C:/Archive/previous.tsv`.
