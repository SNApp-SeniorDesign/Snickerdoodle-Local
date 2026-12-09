bitstream_file=$1
if [ -e "$bitstream_file" ]; then
    cp "$bitstream_file" /boot/system.bit
else
    cp system.bit /boot/system.bit
fi
sync
echo "run reboot when ready"

# Working DMA read: devmem2 0x40400000 w
# New gpio test read: devmem2 0x41200000 w