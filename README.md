# FPGA Verilog Lab: from one LED to theatre lighting

[![FPGA lab](https://github.com/chat-l18l/fpga-verilog-lab/actions/workflows/test.yml/badge.svg)](https://github.com/chat-l18l/fpga-verilog-lab/actions/workflows/test.yml)

Start with a blinking LED. Then send a colour from a control desk to a lamp.
Use Verilog to design the hardware. Run all seven labs **without an FPGA board**.

New to hardware? A processor runs instructions. An FPGA contains circuits that work at the same time.
In lab 06, one circuit receives a command while a second circuit sends the previous colour.
A **testbench** supplies inputs and checks the outputs. A **waveform** shows how signals change with time.

## Start here

1. Install [Git](https://git-scm.com/downloads) and [Pixi](https://pixi.sh/latest/installation/).
2. Open a terminal.
3. Run these commands:

```sh
git clone https://github.com/chat-l18l/fpga-verilog-lab.git
cd fpga-verilog-lab
pixi install --locked
pixi run simulate 01
```

Look for `PASS 01: LED period and reset`. Open [lab 01](labs/01.md).
You can also download the ZIP file from GitHub. Extract the files first. Start in the folder that contains `pixi.toml`.

**Platforms:** Use Linux x86-64 or Windows with WSL2 first. For WSL2, install Pixi inside Linux.
The lock file also includes native Windows x64 and Intel macOS.
On an Apple silicon Mac, use Rosetta with `pixi install -p osx-64 --locked` and `pixi run -p osx-64 test`.
There is no native ARM environment in this project.

## Choose a lab

| Lab | What you will do | Signal to inspect |
| --- | --- | --- |
| [01 Blinky](labs/01.md) | Count clock cycles. Toggle an LED. | `led` |
| [02 Traffic light](labs/02.md) | Build a finite state machine (FSM). | `lights` |
| [03 UART TX](labs/03.md) | Send a byte, one bit at a time. | `tx` |
| [04 UART RX](labs/04.md) | Sample a byte. Detect a bad stop bit. | `valid`, `error` |
| [05 DMX512 transmitter](labs/05.md) | Send a lighting packet. | `dmx` |
| [06 UART to DMX bridge](labs/06.md) | Test the full path from a control desk to a lamp. | `rgb`, `received` |
| [07 DMX RGB dimmer](labs/07.md) | Select channels. Control brightness with PWM. | `red`, `green`, `blue` |

Each lab has three levels. Start with **Basic**. Change one thing at **Intermediate**.
At **Advanced**, add a feature and a test. Keep a copy of the original results.

```mermaid
flowchart LR
    A[Desk or testbench] -->|UART 115200 8N1| B[Bridge 06]
    B --> C[DMX sender 05]
    C -->|DMX512| D[Receiver 07]
    D --> E[RGB PWM]
    D -. Student extension .-> F[WS2812]
```

**Team project:** Read the [interface agreement](docs/protocol.md). Then plan a [theatre lighting demo](docs/theatre.md).
One team can build a microcontroller desk. Other teams can build lights. Use the same DMX channels on each platform.

## Run the tools

| Command | Result |
| --- | --- |
| `pixi run test` | Run all self-checking tests with Icarus Verilog. |
| `pixi run test 04` | Run only lab 04. |
| `pixi run simulate 06` | Run the integration test. Write `build/06.vcd`. |
| `pixi run wave 06` | Run the test and open GTKWave. |
| `pixi run lint` | Use Verilator to check the design code. |
| `pixi run synth` | Use Yosys to make a generic netlist. See `build/06.log` and `build/06.json` for lab 06. |
| `pixi run check` | Run all tests, lint checks and synthesis jobs. |

Use two digits for a lab number. `simulate` and `wave` default to `01`.
`test`, `lint` and `synth` default to all labs. A failed check stops the command.
Pixi installs the tools. Windows uses the WebAssembly version of Yosys.

### Read a waveform

1. Run `pixi run wave 01` on a Linux desktop or WSL with GUI support.
2. Select `tb` in GTKWave.
3. Add `clk`, `rst` and `led` to the trace list.
4. Select **Zoom Full**. Count the rising clock edges between two LED changes.

On Windows or macOS, install GTKWave separately and put `gtkwave` on your `PATH`.
You can also use `pixi run simulate 01` and open `build/01.vcd` in another VCD viewer.
A VCD file stores signal values and time stamps. Tests do not need a display.

## How to work

- Read the design in `rtl/`. Use Verilog-2005 for hardware.
- Read the matching test in `tb/`. Tests use Icarus with `-g2012` for checks such as `$fatal`.
- Predict a result. Run a test. Compare the waveform with your prediction.
- Add a test before you change the circuit. Do not remove a check to get a pass.
- Report the input, expected result, measured result and conclusion.

All designs use a rising clock edge and a synchronous active-high reset (`rst`).
Use positive timing parameters. Testbenches use shorter counts where possible.
The default hardware clock is 12 MHz. Check your board clock before you change the parameters.

**Synthesis is not a board build.** This project does not assign pins or produce a bitstream.
See the [shared hardware lab](docs/hardware.md) for the iCE40 and Tang Nano 9K.

## Troubleshooting

- `pixi` not found: restart the terminal after installation.
- No display: use `simulate` instead of `wave`. Open the VCD file on a desktop.
- `FATAL`: read the first failed check. Look at the input just before that time.
- No signal changes: check `rst`. Then check the time scale and the selected module.
- Tool versions differ: restore `pixi.lock` from Git. Run `pixi install --locked` again.

## Licences

- [MIT](LICENSE-MIT): Verilog, testbenches, automation and configuration.
- [CC BY 4.0](LICENSE-CC-BY-4.0): README, lab sheets, diagrams and other teaching material.

Example credit: *FPGA Verilog Lab*, chat-l18l and contributors, [source](https://github.com/chat-l18l/fpga-verilog-lab), [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/). State what you changed.
