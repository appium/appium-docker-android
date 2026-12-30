#!/bin/bash

if [ -n "${ANDROID_DEVICES}" ]; then
	connected_devices=$(adb devices | awk '$2 == "device" { print $1 }' || true)
	IFS=',' read -r -a array <<<"${ANDROID_DEVICES}"
	for i in "${!array[@]}"; do
		array_device=$(echo "${array[$i]}" | tr -d " ")
		if [ -z "${array_device}" ]; then
			continue
		fi
		match_device="${array_device}"
		if [[ "${match_device}" == \[*\]:* ]]; then
			:
		elif [[ "${match_device}" == \[*\] ]]; then
			match_device="${match_device}:5555"
		elif [[ "${match_device}" == *:*:* ]]; then
			match_device="[${match_device}]:5555"
		elif [[ "${match_device}" != *:* ]]; then
			match_device="${match_device}:5555"
		fi
		if ! printf '%s\n' "${connected_devices}" | grep -Fxq "${match_device}"; then
			echo "Connecting to: ${array_device}"
			adb connect "${array_device}" >/dev/null 2>/dev/null
			#Give time to finish connection
			sleep 2
			adb devices
			echo "Success!"
		fi
	done
fi
