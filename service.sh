#!/sbin/sh

MODDIR=${0%/*}

[ -f "${MODDIR}/config.sh" ] && . "${MODDIR}/config.sh"
[ -f "${MODDIR}/log_manager.sh" ] && . "${MODDIR}/log_manager.sh"
load_config

init_log

mkdir -p "${LOG_DIR}" 2>/dev/null

init_state() {
    if [ ! -f "${STATE_FILE}" ]; then
        echo "last_check_timestamp=0" > "${STATE_FILE}"
        echo "last_restart_timestamp=0" >> "${STATE_FILE}"
        echo "restart_count=0" >> "${STATE_FILE}"
        echo "module_status=enabled" >> "${STATE_FILE}"
    fi
}
init_state

CRON_DIR=/data/local/tmp/cron
mkdir -p "${CRON_DIR}" 2>/dev/null

CRON_ENTRY="*/${CHECK_INTERVAL_SECONDS:-10} * * * * ${MODDIR}/wifi_check.sh >> /dev/null 2>&1"

CHECK_INTERVAL_MIN=$((CHECK_INTERVAL / 60))
if [ "${CHECK_INTERVAL_MIN}" -lt 1 ]; then
    CHECK_INTERVAL_MIN=1
fi

CRON_ENTRY="*/${CHECK_INTERVAL_MIN} * * * * ${MODDIR}/wifi_check.sh >> /dev/null 2>&1"
echo "${CRON_ENTRY}" > "${CRON_DIR}/wifi_monitor"

if ! pgrep -x "crond" > /dev/null 2>&1; then
    crond -c "${CRON_DIR}" 2>/dev/null
fi

write_log "INFO" "模块启动成功，cron定时任务已注册(每${CHECK_INTERVAL_MIN}分钟检查)"
