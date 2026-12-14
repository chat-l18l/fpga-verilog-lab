# Interface agreement: one desk, several lamps

[Lab list](../README.md) · [Team project](theatre.md)

Use **DMX512** between devices. The host UART is a local link to the bridge.
PWM and WS2812 are local outputs on a lamp. Do not send UART commands or pixel data on the DMX cable.

## Local input to the bridge

Use a logic-level UART. Set 115200 bit/s, 8 data bits, no parity and 1 stop bit (8N1).
Send four **binary bytes**. Do not send text, spaces or a line ending.

| Cue | UART bytes (hex) | DMX channels 1, 2, 3 (decimal) |
| --- | --- | --- |
| Blackout | `A5 00 00 00` | 0, 0, 0 |
| Red | `A5 FF 00 00` | 255, 0, 0 |
| Amber | `A5 FF A5 00` | 255, 165, 0 |
| Half green | `A5 00 80 00` | 0, 128, 0 |
| Blue | `A5 00 00 FF` | 0, 0, 255 |
| White | `A5 FF FF FF` | 255, 255, 255 |

`A5` starts a command only when the bridge waits for a new command.
Keep the interval between bytes below 10 ms. A framing error or a timeout discards the partial command.
The last complete colour stays active. There is no checksum or acknowledgement. A lost byte can cause a wrong colour.

## DMX link

One sender drives the bus. All receivers listen. Each packet starts with a low **break** and a high **mark after break** (MAB).
These signals separate the packets. Each slot contains a low start bit, eight data bits and two high stop bits (8N2).
Send the least significant bit first.

| Item | Sender in this lab | Receiver in this lab |
| --- | --- | --- |
| Break | 100 µs plus any reset time | At least 88 µs |
| Mark after break | 16 µs plus one clock | At least 8 µs |
| Bit time | 4 µs (250000 bit/s) | Sample near the centre |
| Slot | 44 µs plus idle time | Check both stop bits |
| Slot 0 | Start code `00` | Ignore other start codes |
| Channels 1–3 | Red, green, blue | Default `ADDRESS = 1` |
| Channels 4–24 | Zero | Ignore unused channels |

Set `CLK_MHZ` to the clock frequency in whole MHz. Set `SLOTS` to 24 through 512.
The default packet has **24 data channels**, not 512. The sender fills extra channels with zero.
With 24 channels the break-to-break interval is at least `100 + 16 + 25 × 44 = 1216 µs`.
The sender adds two clock cycles between slots. It adds one clock after the last slot.
For a real lamp, check its refresh rate limit. Start with 512 channels for a slower refresh.

Set `ADDRESS` to the first of three consecutive channels, from 1 through `SLOTS - 2`.
The receiver applies the three levels together after the third channel. It does not check the rest of the packet.
It holds the last colour if the signal stops. Reset sets black. The PWM period is 255 clocks.
The duty cycle for level `n` is `n / 255`.

This is a teaching subset, not a certified DMX512-A implementation. It does not implement RDM, bus diagnostics or all timing limits.
For equipment design, use the applicable ANSI E1.11 standard from the [ESTA standards library](https://tsp.esta.org/tsp/documents/published_docs.php).
