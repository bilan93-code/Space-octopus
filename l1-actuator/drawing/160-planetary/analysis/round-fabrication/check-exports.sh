#!/bin/sh
set -eu
cd "$(dirname "$0")"
{
    cat audit_exports.m
    printf '%s\n' "audit_exports('../../electronics','../../electronics/review-exports');"
} | runmat --offline -
