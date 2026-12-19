#!/usr/bin/env bash
set -euo pipefail

core_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
script="$core_dir/desktop/redro-update-center.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
mkdir -p "$tmp/bin" "$tmp/etc"
printf 'REDRO_VERSION="2026.12.1"\nREDRO_CHANNEL="testing"\n' > "$tmp/etc/redro-release"

cat > "$tmp/bin/konsole" <<'MOCK'
#!/usr/bin/env bash
printf '%s\n' "$@" > "$REDRO_TEST_ARGS"
MOCK
for command_name in pacman sudo; do
    cat > "$tmp/bin/$command_name" <<'MOCK'
#!/usr/bin/env bash
exit 0
MOCK
done
chmod +x "$tmp/bin/konsole" "$tmp/bin/pacman" "$tmp/bin/sudo"

REDRO_RELEASE_FILE="$tmp/etc/redro-release" \
REDRO_TEST_ARGS="$tmp/args" \
PATH="$tmp/bin:$PATH" \
    bash "$script"

grep -Fx -- '--hold' "$tmp/args"
grep -Fx -- '-e' "$tmp/args"
grep -Fq 'sudo pacman -Syu' "$tmp/args"
grep -Fxq '2026.12.1' "$tmp/args"
grep -Fxq 'testing' "$tmp/args"

echo 'Redro Update Center tests passed.'
