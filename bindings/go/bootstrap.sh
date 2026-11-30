#!/bin/sh
# Start the published local CLI. Requests and responses are JSON Lines.
set -eu

# BEGIN MODEL SELECTORS
requested=${NATIVELANG_CLASSIFY_MODEL:-nativelang-classify-1.5b-q8_0-r3}
case "$requested" in
    nativelang-classify-0.6b-q8_0-r1|tiny) model_id='nativelang-classify-0.6b-q8_0-r1'; selection=''; service_model='nativelang-classify-0.6b-q8_0-r1'; availability='preview'; expected_profile='55f83cc1e18eabb6c996de7163ae6fda636e2e8d103bc35bb74b5e337986a7e8' ;;
    nativelang-classify-1.5b-q8_0-r3|compact|small|dm-classify-compact-r3) model_id='nativelang-classify-1.5b-q8_0-r3'; selection='compact-r3'; service_model='compact'; availability='public'; expected_profile='' ;;
    nativelang-classify-4b-q4_k_m-r1|standard|dm-classify-standard-r1) model_id='nativelang-classify-4b-q4_k_m-r1'; selection='standard-r1'; service_model='standard'; availability='public'; expected_profile='' ;;
    nativelang-classify-32b-q4_k_m-r1|large|dm-classify-large-r1) model_id='nativelang-classify-32b-q4_k_m-r1'; selection=''; service_model='nativelang-classify-32b-q4_k_m-r1'; availability='private'; expected_profile='' ;;
    *) echo "Unknown NATIVELANG_CLASSIFY_MODEL: $requested" >&2; exit 1 ;;
esac
if [ "$availability" = private ]; then echo "$model_id is private and has no SDK download" >&2; exit 1; fi
# END MODEL SELECTORS
if [ "${NATIVELANG_CLASSIFY_SERVICE:-}" = 1 ]; then
    preview="${HOME:?}/.nativelang/classify/preview/bin/classify-service"
    if [ "$availability" = preview ]; then
        [ -x "$preview" ] || { echo "Build the preview service for $model_id first" >&2; exit 1; }
        exec "$preview" infer
    fi
    export NATIVELANG_CLASSIFY_MODEL="$service_model"
    case "$(uname -s)/$(uname -m)" in
        Darwin/arm64) target=darwin-arm64; sha=8a12c1ff3b24896abb2c85d8e948b9ba4e01eed0744e563d97c414220dd77cad ;;
        Darwin/x86_64) target=darwin-amd64; sha=caef7942271e98e7b8242b9d936d5a847b887fd3ef478951b612f36f695e376a ;;
        Linux/aarch64|Linux/arm64) target=linux-arm64; sha=d8aa71771187a882193dbd11ec1cd793acee166244604430967d258683702af1 ;;
        Linux/x86_64) target=linux-amd64; sha=4b878a5d83e59d21995b86060d968631538c87deabd374c19085146f03fa4e44 ;;
        *) echo 'Unsupported Classify service platform' >&2; exit 1 ;;
    esac
    umask 077
    bin="${HOME:?}/.nativelang/classify/bin/service-v1.2.1"
    cli="$bin/classify"
    mkdir -p "$bin"
    # The executable is replaced atomically. Concurrent installs verify the same bytes.
    if [ ! -x "$cli" ] || [ "$(cat "$bin/service.version" 2>/dev/null)" != "$sha" ]; then
        tmp=$(mktemp -d "$bin/.install.XXXXXXXX")
        trap 'rm -rf "$tmp"' EXIT
        curl -q -fsSL --proto '=https' --proto-redir '=https' --retry 2 -o "$tmp/sdk.tgz" \
          "https://github.com/nativelang/classify/releases/download/service-v1.2.1/classify-service-$target.tar.gz"
        case "$target" in darwin-*) digest="shasum -a 256" ;; *) digest=sha256sum ;; esac
        (cd "$tmp" && printf '%s  sdk.tgz\n' "$sha" | $digest -c - >&2)
        tar -xzf "$tmp/sdk.tgz" -C "$tmp"
        chmod 700 "$tmp/classify"
        mv "$tmp/LICENSE.txt" "$bin/service-LICENSE.txt"
        mv "$tmp/classify" "$cli"
        printf '%s\n' "$sha" > "$tmp/version"
        # Keep the documented control command while clients execute their pinned helper.
        # Older packages can independently replace their original control command.
        ln -s "service-v1.2.1/classify" "$bin/../classify" 2>/dev/null || [ -e "$bin/../classify" ]
        mv "$tmp/version" "$bin/service.version"
        rm -rf "$tmp"
        trap - EXIT
    fi
    control=$(mktemp "$bin/.control.XXXXXXXX")
    trap 'rm -f "$control"' EXIT
    cat > "$control" <<'CLASSIFY_CONTROL'
#!/bin/sh
set -eu
# BEGIN MODEL SELECTORS
requested=${NATIVELANG_CLASSIFY_MODEL:-nativelang-classify-1.5b-q8_0-r3}
case "$requested" in
    nativelang-classify-0.6b-q8_0-r1|tiny) model_id='nativelang-classify-0.6b-q8_0-r1'; selection=''; service_model='nativelang-classify-0.6b-q8_0-r1'; availability='preview'; expected_profile='55f83cc1e18eabb6c996de7163ae6fda636e2e8d103bc35bb74b5e337986a7e8' ;;
    nativelang-classify-1.5b-q8_0-r3|compact|small|dm-classify-compact-r3) model_id='nativelang-classify-1.5b-q8_0-r3'; selection='compact-r3'; service_model='compact'; availability='public'; expected_profile='' ;;
    nativelang-classify-4b-q4_k_m-r1|standard|dm-classify-standard-r1) model_id='nativelang-classify-4b-q4_k_m-r1'; selection='standard-r1'; service_model='standard'; availability='public'; expected_profile='' ;;
    nativelang-classify-32b-q4_k_m-r1|large|dm-classify-large-r1) model_id='nativelang-classify-32b-q4_k_m-r1'; selection=''; service_model='nativelang-classify-32b-q4_k_m-r1'; availability='private'; expected_profile='' ;;
    *) echo "Unknown NATIVELANG_CLASSIFY_MODEL: $requested" >&2; exit 1 ;;
esac
if [ "$availability" = private ]; then echo "$model_id is private and has no SDK download" >&2; exit 1; fi
# END MODEL SELECTORS
if [ "$availability" = preview ]; then
    exec "${HOME:?}/.nativelang/classify/preview/bin/classify-service" "$@"
fi
export NATIVELANG_CLASSIFY_MODEL="$service_model"
exec "${HOME:?}/.nativelang/classify/bin/service-v1.2.1/classify" "$@"
CLASSIFY_CONTROL
    if ! cmp -s "$control" "$bin/../classify-service"; then
        chmod 700 "$control"
        mv -f "$control" "$bin/../classify-service"
    fi
    rm -f "$control"
    trap - EXIT
    NATIVELANG_CLASSIFY_MODEL="$service_model" exec "$cli" infer
fi
# Resolve the selected native bundle.
if [ "$availability" = preview ]; then
    local_dir="${HOME:?}/.nativelang/classify/preview/$model_id"
    if [ ! -x "$local_dir/classify" ] || [ ! -f "$local_dir/model/profile.json" ] || [ ! -f "$local_dir/model/model.gguf" ]; then
        echo "Stage the private $model_id bundle in $local_dir first" >&2; exit 1
    fi
    case "$(uname -s)" in Darwin) digest="shasum -a 256" ;; *) digest=sha256sum ;; esac
    (cd "$local_dir/model" && printf '%s  profile.json\n' "$expected_profile" | $digest -c - >/dev/null)
    if [ "${1:-}" = --locate ]; then printf '%s\n' "$local_dir/classify"; exit 0; fi
    exec "$local_dir/classify" infer --profile "$local_dir/model/profile.json"
fi
platform="$(uname -s)/$(uname -m)"
[ "$platform" != Linux/arm64 ] || platform=Linux/aarch64
acceleration=
if [ "$platform/$selection/${NATIVELANG_CLASSIFY_ACCELERATION:-}" = "Darwin/arm64/standard-r1/metal" ]; then
    acceleration=metal
fi
found=
while IFS=, read -r host target version model tag parts sha variant; do
    if [ "$host" = "$platform" ] && [ "$model" = "$selection" ] && [ "$variant" = "$acceleration" ]; then found=1; break; fi
done <<'CLASSIFY_RELEASES'
platform,target,version,model,tag,parts,sha256,acceleration
Darwin/arm64,aarch64-apple-darwin,0.1.2,compact-r3,v0.1.2-dm-classify-compact-r3,1,3661242fcc6346fcfef41112419d494f54a8f3196c773c633aa92db5eb616e24,
Darwin/x86_64,x86_64-apple-darwin,0.1.2,compact-r3,v0.1.2-dm-classify-compact-r3,1,806cc4cecf95f347fb313df4f61ce0e386f613b8b050ef5c7af47115055c53e3,
Linux/aarch64,aarch64-unknown-linux-gnu,0.1.1,compact-r3,v0.1.1-dm-classify-compact-r3,1,2daf0fde2c1a663c31e9913b0563070087d6bc8e3a02e2bb3cd0bf3295c9894a,
Linux/x86_64,x86_64-unknown-linux-gnu,0.1.1,compact-r3,v0.1.1-dm-classify-compact-r3,1,f245e326547df8a090ea6a2d551c0658409346451f764528b6f837dd391d74c5,
Windows/ARM64,aarch64-pc-windows-msvc,0.1.2,compact-r3,v0.1.2-dm-classify-compact-r3,1,3f3b25593f23a010aa7731abd87880e89a445076c8490171d6892b21dbac72c4,
Windows/AMD64,x86_64-pc-windows-msvc,0.1.2,compact-r3,v0.1.2-dm-classify-compact-r3,1,930dac41bdca43ebb9e1cd70d8ea0c4f79da71ada2e9b1dc1a5c38cb8c53e566,
Darwin/arm64,aarch64-apple-darwin,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,3eedbb8f729369754ace0d6daa83aea26d322723d0d499956c011b320701ba88,
Darwin/arm64,aarch64-apple-darwin,0.1.1,standard-r1,v0.1.1-dm-classify-standard-r1,2,170756ee2d5ba4706e974db4c7d9c76958fcc754d5d10951a0da65d0a68241a4,metal
Darwin/x86_64,x86_64-apple-darwin,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,998aee9d4eb1d895222185243a0e0c6e9381c1b99f22dee74baf67dccc40d95c,
Linux/aarch64,aarch64-unknown-linux-gnu,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,81d64421a9cf61490944e73816a9511463492ab1214249dc0a87e3967bcf3ec2,
Linux/x86_64,x86_64-unknown-linux-gnu,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,bcfb9216007748678c417f517f19405c661c6e5d3fe48fc882690e5824c668fe,
Windows/ARM64,aarch64-pc-windows-msvc,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,7463ae150d1aa12fa2ce0f6b2c1a9c8723b56de862d1fe87180684648bd63030,
Windows/AMD64,x86_64-pc-windows-msvc,0.1.0,standard-r1,v0.1.0-dm-classify-standard-r1,2,fa7fddf19ed3ee54294d9c791a0a9f8009954cdd7dee2b00532731d524bcea0b,
CLASSIFY_RELEASES
[ "$found" = 1 ] || { echo "No Classify download for $platform." >&2; exit 1; }
model="dm-classify-$model"

root="${HOME:?Set HOME to your home directory}/.nativelang/classify/$tag"
install="$root/$target"
ready() {
    [ -x "$install/classify" ] && [ -f "$install/model/profile.json" ] && [ -f "$install/model/model.gguf" ]
}

if ! ready; then (
    umask 077
    mkdir -p "$root"
    # A kernel lock survives waiting installers and releases on process exit.
    # Close it at the end of this subshell, before running inference.
    exec 9>>"$root/.$target.lock"
    case "$target" in
        *-darwin) lockf 9 ;;
        *) flock -x 9 ;;
    esac
    if ready; then exit 0; fi
    if [ -e "$install" ] || [ -L "$install" ]; then
        echo "Incomplete Classify installation at $install; move it aside and try again." >&2
        exit 1
    fi

    stage="$root/.$target.partial"
    rm -rf "$stage"
    mkdir -p "$stage/unpacked"
    trap 'rm -rf "$stage"' EXIT
    archive="$stage/package.tar.gz"
    echo "Downloading $model for $target..." >&2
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
    echo 'Verifying Classify download...' >&2
    (
        cd "$stage"
        case "$target" in
            *-darwin) set -- shasum -a 256 ;;
            *) set -- sha256sum ;;
        esac
        printf '%s  package.tar.gz\n' "$sha" | "$@" -c - >&2
    )
    echo 'Unpacking Classify...' >&2
    tar -xzf "$stage/package.tar.gz" -C "$stage/unpacked"
    test -x "$stage/unpacked/classify"
    test -f "$stage/unpacked/model/profile.json"
    test -f "$stage/unpacked/model/model.gguf"
    mv "$stage/unpacked" "$install"
); fi
if [ "${1:-}" = --locate ]; then printf '%s\n' "$install/classify"; exit 0; fi
exec "$install/classify" infer --profile "$install/model/profile.json"
