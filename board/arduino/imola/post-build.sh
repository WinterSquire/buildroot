#!/bin/sh

set -e

FIRMWARE_DIR=$(ls -d output/build/linux-firmware* | head -1)
TARGET_DIR="output/target"

install_firmware()
{
    mkdir -p ${TARGET_DIR}/lib/firmware/qcom/qcm2290
    cp -f ${FIRMWARE_DIR}/qcom/a702_sqe.fw ${TARGET_DIR}/lib/firmware/qcom/
    cp -f ${FIRMWARE_DIR}/qcom/qcm2290/a702_zap.mbn ${TARGET_DIR}/lib/firmware/qcom/qcm2290/
}

if ! install_firmware; then
    echo "failed to install firmware"
fi