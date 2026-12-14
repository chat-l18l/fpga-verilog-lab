# Team project: run a miniature theatre show

[Lab list](../README.md) · [Interface agreement](protocol.md) · [Bench work](hardware.md)

**Challenge:** The director wants a warm entrance, a blue night scene and a blackout.
Build a small control desk and two different lights. Change the desk or a light without changing the other devices.
Use one DMX bus. Decide where to put each function. Document your reasons.

The FPGA bridge and PWM light are working examples. The desk firmware, WS2812 driver and show logic are student designs.
You can complete the design and simulation work without a board.

## Choose a team

| Team | Design task | Evidence before bench time |
| --- | --- | --- |
| Desk (MCU) | Read buttons and sliders. Add a master level, a GO button and blackout. | Input samples, expected commands and a test for switch bounce |
| Link (FPGA or MCU) | Convert commands to DMX or generate DMX directly. | A decoded packet and a timing table |
| Lamp A (FPGA) | Drive three PWM outputs. | Duty cycles at 0, 1, 128, 254 and 255 |
| Lamp B (MCU or FPGA) | Convert the same DMX channels to a WS2812 pixel stream. | A decoded pixel and timing checks for both bit values |
| Integration | Exchange test vectors, not source code. Test another team's device. | A test log with one injected fault and its result |

## Agree before you build

1. Choose one sender. A desk can send UART to the bridge **or** generate DMX itself. Never connect two active senders.
2. Start both lamps on channels 1 to 3. Use the [cue table](protocol.md) as the common test data.
3. Draw each connection. Label the protocol, clock or bit rate, voltage and signal direction.
4. Choose a response to a lost signal. Specify what happens when the signal returns.
5. Set a limit for the delay from a button press to a visible change. Describe how to measure it.

## Run the first rehearsal in simulation

1. Run `pixi run simulate 06`. Find the amber cue and the blackout.
2. Replace the test input with a sequence from the desk team. Use one `host` call for each byte.
3. Check `received` after each cue. Check the PWM duty cycle, not one sample of the output.
4. Request blackout during a fade. Keep moving a slider. Show that the lamp stays dark until the operator releases blackout.
5. Stop the sender in the middle of a packet. Compare the result with your agreed rule.

The supplied bridge holds the last colour. It has no blackout latch. Decide which device must enforce the desk rules.
Use a model for a device that you do not have. Keep the tests when you replace the model.

## Design questions for fast teams

- **Desk:** How do you map the analogue-to-digital converter range to 0–255? How do you prevent a noisy slider from changing a stable cue?
- **WS2812:** Which pixel revision do you have? Read its data sheet. Record the colour order, the high and low times for each bit and the reset time. Can you receive DMX while you update the strip?
- **Independent lamps:** Allocate channels 4 to 6 to lamp B. The example sender fills them with zero. Extend the desk command and sender together. Verify that lamp A still works.
- **Show timing:** How much of the delay comes from input filtering, UART, the DMX packet and the lamp? Measure each part.

## Demonstration

Show a cue change, a fade, a blackout and a recovery. Swap one device with a device from another team.
Submit the interface diagram, test code, one annotated waveform and a short report on a fault you found.
For the hardware extension, add a logic analyser capture and an oscilloscope trace. Share captures with teams that have no board.
