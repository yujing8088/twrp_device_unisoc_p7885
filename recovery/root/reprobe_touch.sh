#!/system/bin/sh
# Re-probe chipone-tddi once the firmware is loaded into SRAM.
sleep 2
echo spi1.0 > /sys/bus/spi/drivers/chipone-tddi/unbind
sleep 1
echo spi1.0 > /sys/bus/spi/drivers/chipone-tddi/bind
