#!/sbin/sh

MODDIR=${0%/*}

[ -f "${MODDIR}/config.sh" ] && . "${MODDIR}/config.sh"
load_config
