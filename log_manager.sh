#!/sbin/sh

init_log() {
    mkdir -p "${LOG_DIR}" 2>/dev/null
    if [ ! -f "${LOG_FILE}" ]; then
        : > "${LOG_FILE}"
    fi
}

write_log() {
    local level="$1"
    local message="$2"
    local timestamp
    timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    local entry="[${timestamp}] [${level}] ${message}"

    echo "${entry}" >> "${LOG_FILE}" 2>/dev/null

    rotate_log
}

rotate_log() {
    if [ ! -f "${LOG_FILE}" ]; then
        return
    fi

    local file_size
    file_size=$(wc -c < "${LOG_FILE}" 2>/dev/null || echo 0)

    if [ "${file_size}" -ge "${LOG_MAX_SIZE}" ]; then
        local i
        i=${LOG_MAX_ARCHIVE}
        while [ "${i}" -gt 0 ]; do
            local prev=$((i - 1))
            if [ "${prev}" -eq 0 ]; then
                if [ -f "${LOG_FILE}.${i}" ]; then
                    rm -f "${LOG_FILE}.${i}" 2>/dev/null
                fi
                mv -f "${LOG_FILE}" "${LOG_FILE}.1" 2>/dev/null
            else
                if [ -f "${LOG_FILE}.${prev}" ]; then
                    if [ -f "${LOG_FILE}.${i}" ]; then
                        rm -f "${LOG_FILE}.${i}" 2>/dev/null
                    fi
                    mv -f "${LOG_FILE}.${prev}" "${LOG_FILE}.${i}" 2>/dev/null
                fi
            fi
            i=$((i - 1))
        done

        : > "${LOG_FILE}"
    fi
}
