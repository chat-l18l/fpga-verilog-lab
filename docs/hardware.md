# Shared hardware lab

[Lab list](../README.md) · [Interface agreement](protocol.md) · [Team project](theatre.md)

**First run `pixi run check`.** Use the bench only after your simulation passes.
Book one short session per team. Bring the test vectors and a list of expected times.
Leave the board available for the next team while you analyse the files.

## Prepare a board wrapper

The design files do not contain pin assignments. Use a separate top module for each board.
Do not change the protocol modules to select pins. Check the exact board revision and schematic.

| Board | Check before the build |
| --- | --- |
| Lattice iCE40 | Identify the board model, FPGA part, package, oscillator and programmer. The family name does not specify the pins. |
| Sipeed Tang Nano 9K | Check the [board documentation](https://wiki.sipeed.com/hardware/en/tang/Tang-Nano-9K/Nano-9K.html). For a 27 MHz clock, use `CLK_MHZ = 27`. Check LED polarity. |

1. Identify the clock pin and its frequency. Add a clock constraint.
2. Check each I/O bank voltage. Map the LED, reset and serial pins in a board-specific constraint file.
3. Synchronise the reset input. Provide an active-high reset for at least two rising edges.
4. Set `HALF_PERIOD` to half the clock frequency for a 1 Hz blink. For a UART, round `clock_hz / baud_rate` to the nearest integer.
5. Simulate the wrapper. Use the correct device tools for synthesis, placement, routing and timing checks. These steps are not part of `pixi run synth`.
6. Ask the instructor to check the connections before you apply power. Test Blinky first.

## Connect the bench

Use low-voltage lab equipment. Do not connect this teaching design to a live theatre rig.

- Use a compatible logic-level UART adapter. Do not connect RS-232 voltages to a GPIO pin.
- Use a DMX-capable RS-485 transceiver between the logic pins and the cable at each end. Check driver enable and polarity. Use one transmitter and a daisy chain. Terminate the far end with 120 Ω across the data pair.
- Use a suitable LED driver and current limit. Use a separate supply with sufficient current for a strip. Check logic levels. Do not power a strip from an FPGA pin.
- Check the instrument input limits and ground reference. Probe the logic side first. Do not attach a grounded probe clip to a differential data wire. Use a suitable differential probe for the bus.

## Measure two different things

| Instrument | Action | Record |
| --- | --- | --- |
| Logic analyser | Capture host RX, transmitter logic and receiver logic. Start at 10 MS/s or faster. Trigger on the break. | Decode host 115200 8N1 and DMX 250000 8N2. Record the start code, three levels and command delay. |
| Oscilloscope | Probe the logic output with a short ground connection at the circuit reference. Trigger on a falling edge. | Measure voltage, rise time, bit time and pulse width. Compare the PWM duty cycle with `level / 255`. |

Capture at least two packets. For WS2812, select a sample rate that gives at least ten samples in the shortest pulse.
A logic analyser can decode a correct byte even if the voltage margin is small. Use the scope to check that margin.

| Signal | Expected | Measured | Difference | Explanation |
| --- | --- | --- | --- | --- |
| DMX bit | 4 µs | | | |
| Break outside reset | 100 µs | | | |
| MAB | 16 µs + one clock | | | |
| PWM at level 128 | 128 / 255 | | | |
| Desk to lamp | Team limit | | | |

Save the raw captures, clock frequency, instrument settings and board revision. Compare the traces with `build/06.vcd`.
