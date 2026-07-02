Arduino Uno Q
=============

#### Configure
```
$ make arduino_imola_defconfig
```

#### Build
```
$ make
```

#### Flash

```
$ cd output/depoly
$ qdl --storage emmc prog_firehose_ddr.elf rawprogram0.xml
```


#### Resource:
- qdl: https://github.com/linux-msm/qdl
- firmware: http://downloads.arduino.cc/debian-im/unoq-bootloader-emmc-linux-251020.zip
- mkbootimg: https://android.googlesource.com/platform/system/tools/mkbootimg