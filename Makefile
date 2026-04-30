objcopy:
	#cargo objcopy --release -- -O binary target/app.bin
	cargo objcopy --target thumbv7em-none-eabihf -- -O binary target/app.bin
	readelf target/thumbv7em-none-eabihf/debug/blinky-rust --sections | egrep '\s080'
	readelf target/thumbv7em-none-eabihf/debug/blinky-rust --file-header | grep 'Entry point address'


.DEFAULT_GOAL := flash
flash:	objcopy
	openocd -f interface/stlink.cfg -f target/stm32f4x.cfg \
		-c "program target/app.bin 0x08000000 verify reset exit"


dfu:	objcopy
	## dfu-bootloader must be installed first (see README.md)
	## required offset for the bootloader must be defined at memory.x
	dfu-util -D target/app.bin

gdb:
	cargo build
	ls /dev/ttyACM*
	## example: blink 10 times
	gdb	-iex 'target extended-remote /dev/ttyACM0' -iex 'target extended-remote /dev/ttyACM1' \
		-iex 'monitor swdp_scan' -iex 'attach 1' \
		-iex 'file target/thumbv7m-none-eabi/debug/blinky-rust' \
	        -iex 'load' \
		-iex 'break blinky_rust::led_off' \
		-iex 'run' \
		-iex 'continue 10' \
