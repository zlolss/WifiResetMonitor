#!/sbin/sh

MODDIR=${0%/*}
[ -f "${MODDIR}/config.sh" ] && . "${MODDIR}/config.sh"
[ -f "${MODDIR}/log_manager.sh" ] && . "${MODDIR}/log_manager.sh"
load_config

init_state() {
    mkdir -p "${LOG_DIR}" 2>/dev/null
    if [ ! -f "${STATE_FILE}" ]; then
        echo "last_check_timestamp=0" > "${STATE_FILE}"
        echo "last_restart_timestamp=0" >> "${STATE_FILE}"
        echo "restart_count=0" >> "${STATE_FILE}"
        echo "module_status=enabled" >> "${STATE_FILE}"
    fi
}

read_state() {
    local key="$1"
    local default="${2:-}"
    if [ -f "${STATE_FILE}" ]; then
        local value
        value=$(grep "^${key}=" "${STATE_FILE}" 2>/dev/null | head -1 | cut -d'=' -f2)
        if [ -n "${value}" ]; then
            echo "${value}"
            return
        fi
    fi
    echo "${default}"
}

write_state() {
    local key="$1"
    local value="$2"

    if [ -f "${STATE_FILE}" ]; then
        if grep -q "^${key}=" "${STATE_FILE}" 2>/dev/null; then
            local tmp_file="${STATE_FILE}.tmp"
            sed "s/^${key}=.*/${key}=${value}/" "${STATE_FILE}" > "${tmp_file}" 2>/dev/null
            mv -f "${tmp_file}" "${STATE_FILE}" 2>/dev/null
        else
            echo "${key}=${value}" >> "${STATE_FILE}"
        fi
    else
        mkdir -p "${LOG_DIR}" 2>/dev/null
        echo "${key}=${value}" > "${STATE_FILE}"
    fi
}

check_wifi_enabled() {
    local wifi_on
    wifi_on=$(settings get global wifi_on 2>/dev/null)
    if [ $? -ne 0 ]; then
        echo "error"
        return
    fi

    if [ "${wifi_on}" = "1" ]; then
        echo "enabled"
    else
        echo "disabled"
    fi
}

check_wifi_status() {
    local wifi_info
    wifi_info=$(dumpsys wifi 2>/dev/null | grep "mWifiInfo")
    if [ $? -ne 0 ] || [ -z "${wifi_info}" ]; then
        echo "error"
        return
    fi

    local bssid
    bssid=$(echo "${wifi_info}" | grep -o "BSSID: [^,)]*" | head -1 | cut -d' ' -f2)
    if [ -n "${bssid}" ] && [ "${bssid}" != "null" ] && [ "${bssid}" != "00:00:00:00:00:00" ]; then
        echo "connected"
    else
        echo "disconnected"
    fi
}

should_restart_wifi() {
    local last_restart
    last_restart=$(read_state "last_restart_timestamp" "0")
    if [ "${last_restart}" -eq 0 ]; then
        echo "true"
        return
    fi

    local now
    now=$(date +%s)
    local elapsed=$((now - last_restart))
    if [ "${elapsed}" -ge "${RESTART_COOLDOWN}" ]; then
        echo "true"
    else
        echo "false"
    fi
}

if [ -f "${MODDIR}/disable" ]; then
    exit 0
fi

init_state

now=$(date +%s)

wifi_enabled=$(check_wifi_enabled)
case "${wifi_enabled}" in
    disabled)
        write_log "INFO" "WiFi开关已关闭，跳过检查"
        write_state "last_check_timestamp" "${now}"
        exit 0
        ;;
    error)
        write_log "ERROR" "WiFi开关状态查询失败"
        write_state "last_check_timestamp" "${now}"
        exit 0
        ;;
esac

wifi_status=$(check_wifi_status)

case "${wifi_status}" in
    connected)
        write_log "INFO" "WiFi状态检查: 已连接"
        write_state "last_check_timestamp" "${now}"
        ;;
    disconnected)
        write_log "INFO" "WiFi状态检查: 未连接"
        should_restart=$(should_restart_wifi)

        if [ "${should_restart}" = "true" ]; then
            write_log "WARN" "触发WiFi重启"

            if [ -f "${MODDIR}/wifi_reboot.sh" ]; then
                . "${MODDIR}/wifi_reboot.sh"
                restart_wifi
                result=$?

                if [ ${result} -eq 0 ]; then
                    write_state "last_restart_timestamp" "${now}"
                    local_count=$(read_state "restart_count" "0")
                    write_state "restart_count" $((local_count + 1))
                    write_log "INFO" "WiFi重启完成"
                fi
            else
                write_log "ERROR" "wifi_reboot.sh不存在"
            fi
        else
            write_log "WARN" "跳过重启(冷却中)"
        fi

        write_state "last_check_timestamp" "${now}"
        ;;
    error)
        write_log "ERROR" "WiFi状态查询失败"
        write_state "last_check_timestamp" "${now}"
        ;;
esac
