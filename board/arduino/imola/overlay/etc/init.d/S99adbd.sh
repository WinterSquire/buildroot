#!/bin/sh

set -e

BOARD_MODEL="Imola"
ID_PRODUCT=0x0078
ID_VENDOR=0x2341
CONFIGFS_DIR="/sys/kernel/config/usb_gadget/g1"
SERIAL_NUMBER_CMD="echo 1225 | sha256sum | cut -d ' ' -f 1"
UDC="g1"

# if [ "$BOARD_MODEL" = "Imola" ]; then
# 	ID_PRODUCT=0x0078
# 	ID_VENDOR=0x2341
# 	SERIAL_NUMBER_CMD="cat /sys/devices/soc0/serial_number"
# else
# 	# unrecognized board, set adb original values
# 	ID_PRODUCT=0x0100
# 	ID_VENDOR=0x18D1
# 	SERIAL_NUMBER_CMD="sha256sum /etc/machine-id | cut -d' ' -f1"
# fi

UDC="${ADBD_GADGET_UDC}"
if [ "${UDC}" ] && [ ! -e "/sys/class/udc/${UDC}" ]
then
    echo "ERROR: /sys/class/udc/${UDC} doesn't exist!" >&2
    echo "Please check the contents of ADBD_GADGET_UDC" >&2
    exit 1
fi

if [ -z "${UDC}" ] && [ -d "/sys/class/udc" ]
then
    UDC="$(ls /sys/class/udc | head -1)"
fi


setup()
{
    # Create USB gadget config
    # Note: vendor ID 0x18d1 is Google's ID, this allows the gadget to be
    # properly matched by the udev rules shipped by the Android SDK
    mkdir -p ${CONFIGFS_DIR}/configs/c.1
    cd ${CONFIGFS_DIR}

    mkdir -p strings/0x409
    mkdir -p configs/c.1/strings/0x409

    echo ${ID_PRODUCT} > idProduct
    echo ${ID_VENDOR} > idVendor

    echo "Arduino" > strings/0x409/manufacturer
    echo "Uno Q - $(cat /etc/hostname)" > strings/0x409/product
    # Derive the serial number from the machine-id so it's unique
    echo "$(eval ${SERIAL_NUMBER_CMD})" > strings/0x409/serialnumber

    echo "ADB Configuration" > configs/c.1/strings/0x409/configuration
    echo 120 > configs/c.1/MaxPower

    # Add ADB config using FunctionFS
    mkdir -p functions/ffs.adb
    ln -s functions/ffs.adb configs/c.1

    # Mount FunctionFS where adbd expects it
    mkdir -p /dev/usb-ffs/adb
    mount -t functionfs adb /dev/usb-ffs/adb -o uid=1000,gid=1000 
 
    # create the acm (serial) function with unique name
    mkdir -p functions/acm.GS0
    # assign acm function to configuration
    ln -s functions/acm.GS0 configs/c.1
}

activate()
{
    echo ${UDC}
    echo "${UDC}" > ${CONFIGFS_DIR}/UDC
}

reset() {
    umount /dev/usb-ffs/adb
    rmdir /dev/usb-ffs/adb
    rm ${CONFIGFS_DIR}/configs/c.1/ffs.adb
    rm ${CONFIGFS_DIR}/configs/c.1/acm.GS0
    rmdir ${CONFIGFS_DIR}/configs/c.1/strings/0x409/
    rmdir ${CONFIGFS_DIR}/configs/c.1/
    rmdir ${CONFIGFS_DIR}/functions/ffs.adb
    rmdir ${CONFIGFS_DIR}/strings/0x409/
    rmdir ${CONFIGFS_DIR}

}

start()
{
    echo "Starting adbd"

    if [ -d "${UDC}" ]; then
        exit 0
    fi

    echo "setup udc"
    setup

    echo "activate udc"
    activate
}

stop()
{
    echo "Stoping adbd"

    if [ ! -d "${UDC}" ]; then
        exit 0
    fi
    
}

case "$1" in
    "start") start ;;
    "stop") stop ;;
    *) echo "Usage: $0 [start|stop]"; exit 1 ;;
esac
