// std and main are not available for bare metal software
#![no_std]
#![no_main]

use cortex_m_rt::entry;
use panic_halt as _;
use stm32f4xx_hal::{pac, prelude::*};

pub const DELAY_MS: u32 = 100;

#[entry]
fn main() -> ! {
    let dp = pac::Peripherals::take().unwrap();
    let cp = cortex_m::Peripherals::take().unwrap();

    let rcc = dp.RCC.constrain();
    let clocks = rcc.cfgr.sysclk(84.MHz()).freeze();

    // Nucleo F401RE onboard LED (LD2) is on PA5
    let gpioa = dp.GPIOA.split();
    let mut led = gpioa.pa5.into_push_pull_output();

    let mut delay = cp.SYST.delay(&clocks);

    loop {
        delay.delay_ms(DELAY_MS);
        led.set_high();
        delay.delay_ms(DELAY_MS);
        led.set_low();
    }
}
