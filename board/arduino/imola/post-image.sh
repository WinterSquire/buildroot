#!/bin/sh

set -eu

IMAGE_DIR="output/images"
BOOT_DIR="output/images/boot"
DEPLOY_DIR="output/deploy"
DTB_NAME="qrb2210-arduino-imola-base"
BOOT_NAME="boot.vfat"
ROOT_NAME="rootfs.ext4"
BOARD_DIR=$(dirname $0)

ABOOT_KERNEL="u-boot.bin.gz-dtb"
ABOOT_OUTPUT="boot.img"

build_android_image()
{
    echo "Building Android Image"

    # make empty ramdisk
    touch "${IMAGE_DIR}/empty-ramdisk"

    rm ${IMAGE_DIR}/u-boot.bin.gz
    rm ${IMAGE_DIR}/${ABOOT_KERNEL}
    rm ${IMAGE_DIR}/${ABOOT_OUTPUT}

    gzip -k "${IMAGE_DIR}/u-boot.bin"
    cat ${IMAGE_DIR}/u-boot.bin.gz ${IMAGE_DIR}/${DTB_NAME}.dtb > ${IMAGE_DIR}/${ABOOT_KERNEL}

    # make boot image
    support/scripts/mkbootimg.py \
        --base "0x80000000" \
        --pagesize "4096" \
        --ramdisk ${IMAGE_DIR}/empty-ramdisk \
        --kernel ${IMAGE_DIR}/${ABOOT_KERNEL}  \
        --cmdline "root=/dev/notreal" \
        --output ${IMAGE_DIR}/${ABOOT_OUTPUT}
}

if ! build_android_image; then
    echo "failed to create android image"
fi

create_boot_partition()
{
    echo "Creating Boot Partition"

    mkdir -p ${BOOT_DIR}

    cp -f ${IMAGE_DIR}/Image ${BOOT_DIR}
    cp -f ${IMAGE_DIR}/boot.scr ${BOOT_DIR}
    cp -f ${IMAGE_DIR}/${DTB_NAME}.dtb ${BOOT_DIR}

    dd if=/dev/zero of=${IMAGE_DIR}/${BOOT_NAME} bs=1M count=512
    mkfs.vfat -F 32 -n ESP ${IMAGE_DIR}/${BOOT_NAME}
    mcopy -s -i ${IMAGE_DIR}/${BOOT_NAME} ${BOOT_DIR}/* ::
}

if ! create_boot_partition; then
    echo "failed to create boot partition"
fi 

copy_to_deploy()
{
    mkdir -p ${DEPLOY_DIR}
    cp -f ${IMAGE_DIR}/${ABOOT_OUTPUT} ${DEPLOY_DIR}
    cp -f ${IMAGE_DIR}/${BOOT_NAME} ${DEPLOY_DIR}
    cp -f ${IMAGE_DIR}/${ROOT_NAME} ${DEPLOY_DIR}
    cp -f ${BOARD_DIR}/rawprogram0.xml ${DEPLOY_DIR}
}

copy_to_deploy

echo "ready to deploy"