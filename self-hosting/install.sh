#!/bin/sh
# Install the server and model together in ./classify-server.
set -eu

fail() { printf '%s\n' "$1" >&2; exit 1; }
if [ -e classify-server ] || [ -L classify-server ]; then
    fail "classify-server already exists. To install a new copy, choose an empty folder."
fi

# BEGIN MODEL SELECTORS
requested=${NATIVELANG_CLASSIFY_MODEL:-dm-classify-1.5b-q8_0-r3}
case "$requested" in
    dm-classify-0.6b-q8_0-r1|tiny) model_id='dm-classify-0.6b-q8_0-r1'; selection=''; service_model='dm-classify-0.6b-q8_0-r1'; availability='preview'; expected_profile='926604b0747b269d6e75f4bcb64b6504b03dbce5dda97c4ea8aff664734e2049' ;;
    dm-classify-1.5b-q8_0-r3|compact|small|dm-classify-compact-r3) model_id='dm-classify-1.5b-q8_0-r3'; selection='compact-r3'; service_model='compact'; availability='public'; expected_profile='' ;;
    dm-classify-4b-q4_k_m-r1|standard|dm-classify-standard-r1) model_id='dm-classify-4b-q4_k_m-r1'; selection='standard-r1'; service_model='standard'; availability='public'; expected_profile='' ;;
    dm-classify-32b-q4_k_m-r1|large|dm-classify-large-r1) model_id='dm-classify-32b-q4_k_m-r1'; selection=''; service_model='dm-classify-32b-q4_k_m-r1'; availability='private'; expected_profile='' ;;
    *) echo "Unknown NATIVELANG_CLASSIFY_MODEL: $requested" >&2; exit 1 ;;
esac
if [ "$availability" = private ]; then echo "$model_id is private and has no SDK download" >&2; exit 1; fi
# END MODEL SELECTORS
# Resolve the selected native bundle.
if [ "$availability" = preview ]; then fail "$model_id has no public server download"; fi
platform="$(uname -s)/$(uname -m)"
[ "$platform" != Linux/arm64 ] || platform=Linux/aarch64
found=
while IFS=, read -r host target version model tag parts sha; do
    if [ "$host" = "$platform" ] && [ "$model" = "$selection" ]; then found=1; break; fi
done <<'CLASSIFY_RELEASES'
platform,target,version,model,tag,parts,sha256
Darwin/arm64,aarch64-apple-darwin,0.1.1,compact-r3,v0.1.1-dm-classify-compact-r3,1,666b9583ff4794f1537af8b6d2b60e98c383ebb87892b990066c68a1c02d219b
Darwin/x86_64,x86_64-apple-darwin,0.1.0,compact-r3,v0.1.0-dm-classify-compact-r3-desktop,1,64f13c257f242d79348f75f8d5621ffb8a938d7ea4d88000a5dcf71ed0709988
Linux/aarch64,aarch64-unknown-linux-gnu,0.1.1,compact-r3,v0.1.1-dm-classify-compact-r3,1,2daf0fde2c1a663c31e9913b0563070087d6bc8e3a02e2bb3cd0bf3295c9894a
Linux/x86_64,x86_64-unknown-linux-gnu,0.1.1,compact-r3,v0.1.1-dm-classify-compact-r3,1,f245e326547df8a090ea6a2d551c0658409346451f764528b6f837dd391d74c5
Windows/ARM64,aarch64-pc-windows-msvc,0.1.0,compact-r3,v0.1.0-dm-classify-compact-r3-desktop,1,b5ef5a9dbccef6f4a69de7bb1248f6f3cb6a1fe6ffb4b20c02b41254b24aa7a5
Windows/AMD64,x86_64-pc-windows-msvc,0.1.0,compact-r3,v0.1.0-dm-classify-compact-r3-desktop,1,683798bee161c422bd97391bd8ed194f3922314609a703d0f3a048ea94dd99cb
Darwin/arm64,aarch64-apple-darwin,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,3eedbb8f729369754ace0d6daa83aea26d322723d0d499956c011b320701ba88
Darwin/x86_64,x86_64-apple-darwin,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,998aee9d4eb1d895222185243a0e0c6e9381c1b99f22dee74baf67dccc40d95c
Linux/aarch64,aarch64-unknown-linux-gnu,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,81d64421a9cf61490944e73816a9511463492ab1214249dc0a87e3967bcf3ec2
Linux/x86_64,x86_64-unknown-linux-gnu,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,bcfb9216007748678c417f517f19405c661c6e5d3fe48fc882690e5824c668fe
Windows/ARM64,aarch64-pc-windows-msvc,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,7463ae150d1aa12fa2ce0f6b2c1a9c8723b56de862d1fe87180684648bd63030
Windows/AMD64,x86_64-pc-windows-msvc,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,fa7fddf19ed3ee54294d9c791a0a9f8009954cdd7dee2b00532731d524bcea0b
CLASSIFY_RELEASES
[ "$found" = 1 ] || { echo "No Classify download for $platform." >&2; exit 1; }
model="dm-classify-$model"

work=$(mktemp -d ./.classify-install.XXXXXXXX)
trap 'rm -rf "$work"' EXIT
trap 'exit 1' HUP INT TERM

archive="$work/server.tar.gz"
name="classify-server-$version-$model-$target.tar.gz"
url="https://github.com/nativelang/classify-artifacts/releases/download/$tag"
download() {
    curl -q --fail --location --silent --show-error --proto '=https' --proto-redir '=https' --output "$1" "$2"
}
if [ "$parts" = 1 ]; then
    download "$archive" "$url/$name"
else
    i=1
    while [ "$i" -le "$parts" ]; do
        suffix=$(printf 'part-%04d-of-%04d' "$i" "$parts")
        download - "$url-manual/$name.$suffix" >> "$archive"
        i=$((i + 1))
    done
fi

verify() {
    if [ "$(uname -s)" = Darwin ]; then
        actual=$(shasum -a 256 "$1")
    else
        actual=$(sha256sum "$1")
    fi
    [ "${actual%% *}" = "$2" ] || fail "Download did not match its checksum. Run the installer again."
}
verify "$archive" "$sha"
mkdir "$work/classify-server"
tar -xzf "$archive" -C "$work/classify-server"
[ -x "$work/classify-server/classify" ] || fail "The archive is missing the server."
curl -q -fL https://raw.githubusercontent.com/nativelang/classify/90bbb5b0921ae8f013af100e08a100cf0dcdf45b/self-hosting/start -o "$work/classify-server/start"
verify "$work/classify-server/start" 4a664420a21529ff201f5c036199920a466dd3bd4be5d8078bfc4554ea946ff9
chmod +x "$work/classify-server/start"
mv -n "$work/classify-server" .
[ ! -d "$work/classify-server" ] || fail "classify-server already exists. The existing folder was kept."
printf '%s\n' 'Installed. Start the server with ./classify-server/start'
