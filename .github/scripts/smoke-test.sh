#!/bin/sh
# Runs the enclave-cli a release archive holds. The unit tests run the CLI as an ordinary .NET
# assembly, so they cannot catch a failure that exists only in the published single-file
# executable or in the archive. No command here makes a network call.
#
# POSIX sh, because it also runs inside Alpine containers, which have no bash.
#
# Usage: smoke-test.sh <archive> <expected-version>
set -eu

archive=$1
expected=$2

fail() {
  echo "::error::$1"
  exit 1
}

work=$(mktemp -d)
trap 'rm -rf "$work"' EXIT
mkdir "$work/unpacked" "$work/home"

# The zip is the Windows build (ci.yml, the Package steps). There this runs in Git for Windows'
# sh, and not every Git for Windows release includes unzip
# (https://github.com/actions/runner-images/issues/15504). Windows' own tar reads zip files; it is
# named by its full path because Git's tar, which does not, comes first on PATH. cygpath -S prints
# System32.
case "$archive" in
  *.zip)
    "$(cygpath -S)/tar.exe" -xf "$archive" -C "$work/unpacked"
    exe=$work/unpacked/enclave-cli.exe
    ;;
  *.tar.gz)
    tar -xzf "$archive" -C "$work/unpacked"
    exe=$work/unpacked/enclave-cli
    ;;
  *)
    fail "$archive is not a .zip or a .tar.gz"
    ;;
esac

# The licence requires its notice in "all copies or substantial portions of the Software"
# (LICENSE, MIT), so the archive carries it.
[ -f "$work/unpacked/LICENSE" ] || fail "$archive holds no LICENSE"

# An empty home directory and no ENCLAVE_ variables, so the output depends only on the archive and
# no token on the machine reaches the API. In any case, because environment variable names are not
# case-sensitive on Windows
# (https://learn.microsoft.com/dotnet/api/system.environment.getenvironmentvariable).
for name in $(env | sed -n 's/^\([Ee][Nn][Cc][Ll][Aa][Vv][Ee]_[A-Za-z0-9_]*\)=.*/\1/p'); do
  unset "$name"
done
HOME=$work/home
export HOME

# On Windows the CLI's home directory is the profile folder, FOLDERID_Profile, which neither HOME
# nor USERPROFILE changes (dotnet/runtime release/10.0, Environment.Win32.cs GetFolderPathCore), so
# the script stops when that folder holds a credentials file, whose token org list would send to
# the API. cygpath -F 40 prints that folder: 40 is CSIDL_PROFILE
# (https://learn.microsoft.com/windows/win32/shell/csidl).
case "$archive" in
  *.zip)
    profile=$(cygpath -w -F 40)
    credentials=$(cygpath -u "$profile")/.enclave/credentials.json
    # The CLI names the file by its Windows path, and JSON escapes each backslash as \\.
    named=$(printf '%s\\.enclave\\credentials.json' "$profile" | sed 's/\\/\\\\/g')
    ;;
  *)
    credentials=$HOME/.enclave/credentials.json
    named=$credentials
    ;;
esac
[ ! -e "$credentials" ] || fail "$credentials exists, and enclave-cli org list would send its token to the API"

run() {
  status=0
  "$exe" "$@" >"$work/stdout" 2>"$work/stderr" || status=$?
}

actual=$("$exe" --version)
echo "enclave-cli --version: $actual"

case "$actual" in
  "$expected+"*) ;;
  *)
    echo "::error::expected a version starting '$expected+', got '$actual'"
    exit 1
    ;;
esac

# The stock alpine:3.22 and almalinux:8 images have neither jq nor python, so this checks the
# indented form the CLI writes (src/Enclave.Cli/Core/CliJson.cs, Output): { as the first byte, so
# no byte order mark, and } as the last line, so the document is complete. Indented output ends
# lines with Environment.NewLine, \r\n on Windows
# (https://learn.microsoft.com/dotnet/api/system.text.json.jsonserializeroptions.newline).
run commands
[ "$status" -eq 0 ] || fail "enclave-cli commands exited $status: $(cat "$work/stderr")"
# commands reads no token and makes no call, so stderr stays empty.
[ ! -s "$work/stderr" ] || fail "enclave-cli commands wrote to stderr: $(cat "$work/stderr")"
tr -d '\r' <"$work/stdout" >"$work/commands.json"
[ "$(head -c 1 "$work/commands.json")" = "{" ] || fail "enclave-cli commands output does not start with {"
[ "$(tail -n 1 "$work/commands.json")" = "}" ] || fail "enclave-cli commands output does not end with }"
grep -q '^  "commands": \[$' "$work/commands.json" || fail "enclave-cli commands output has no commands array"
grep -q '^  "errors": \[$' "$work/commands.json" || fail "enclave-cli commands output has no errors array"
grep -q '"command": "org list",' "$work/commands.json" || fail "enclave-cli commands does not describe org list"
grep -q '"code": "token_missing",' "$work/commands.json" || fail "enclave-cli commands does not list token_missing"
echo "enclave-cli commands: exit 0, a JSON document on stdout"

# The release binary is trimmed (Enclave.Cli.csproj), and a dry run writes the request model
# Enclave.Sdk.Api builds, so this shows the SDK's JSON still works in it. The organisation is
# given by ID, so no lookup is made, and a dry run sends nothing (spec/cli-surface.md "Dry run").
# The token is not a real one.
status=0
ENCLAVE_CLI_PAT=smoke-test ENCLAVE_CLI_ORG_ID=00000000000000000000000000000001 \
  "$exe" key create smoke-test --tags smoke --dry-run >"$work/stdout" 2>"$work/stderr" || status=$?
[ "$status" -eq 0 ] || fail "enclave-cli key create --dry-run exited $status: $(cat "$work/stderr")"
[ ! -s "$work/stderr" ] || fail "enclave-cli key create --dry-run wrote to stderr: $(cat "$work/stderr")"
grep -q '"dryRun": true,' "$work/stdout" || fail "enclave-cli key create --dry-run printed no dry run: $(cat "$work/stdout")"
grep -q '"description": "smoke-test",' "$work/stdout" || fail "enclave-cli key create --dry-run printed no request body: $(cat "$work/stdout")"
echo "enclave-cli key create --dry-run: exit 0, the request on stdout"

# With no token the CLI exits 3 before any call (spec/cli-surface.md "Errors and exit codes"). The
# error names the credentials file, which shows the CLI looked in the home directory worked out
# above. The error is indented over several lines, so the code and the path are each found on
# their own.
run org list
[ "$status" -eq 3 ] || fail "enclave-cli org list exited $status, expected 3: $(cat "$work/stderr")"
[ ! -s "$work/stdout" ] || fail "enclave-cli org list wrote to stdout: $(cat "$work/stdout")"
grep -q 'token_missing' "$work/stderr" || fail "expected a token_missing error from enclave-cli org list, got: $(cat "$work/stderr")"
grep -qF "$named" "$work/stderr" || fail "expected the token_missing error to name $credentials, got: $(cat "$work/stderr")"
echo "enclave-cli org list: exit 3, token_missing on stderr"
