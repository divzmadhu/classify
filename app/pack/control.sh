#!/bin/sh
set -eu
# BEGIN MODEL SELECTORS
# END MODEL SELECTORS
if [ "$availability" = preview ]; then
    exec "${HOME:?}/.nativelang/classify/preview/bin/classify-service" "$@"
fi
export NATIVELANG_CLASSIFY_MODEL="$service_model"
exec "${HOME:?}/.nativelang/classify/bin/service-v1.1.1/classify" "$@"
