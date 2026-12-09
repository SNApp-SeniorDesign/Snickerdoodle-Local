bitstream_file=$1
if [ -e "$bitstream_file" ]; then
    cp "$bitstream_file" /boot/system.bit
else
    cp system.bit /boot/system.bit
fi
sync
echo "this should return a number after reboot: devmem2 0x40400000 w"
echo "run reboot when ready"