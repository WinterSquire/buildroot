setenv bootargs "console=ttyMSM0,115200 root=/dev/mmcblk0p68 rootwait rw earlycon"

mmc dev 0

load mmc 0:43 ${kernel_addr_r}    Image
load mmc 0:43 ${fdt_addr_r}       qrb2210-arduino-imola-base.dtb

booti ${kernel_addr_r} - ${fdt_addr_r}