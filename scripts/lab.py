"""Run one lab or check all designs. Use only the Python standard library."""

import argparse
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
# Put the top module first. List its dependencies after it.
LABS = {
    '01': ['blinky'],
    '02': ['traffic_light'],
    '03': ['uart_tx'],
    '04': ['uart_rx'],
    '05': ['dmx_tx', 'uart_tx'],
    '06': ['bridge', 'uart_rx', 'dmx_tx', 'uart_tx'],
    '07': ['rgb_dimmer', 'dmx_rx', 'uart_rx'],
}


def run(*args, **kwargs):
    subprocess.run(args, check=True, timeout=120, **kwargs)


def check(action, lab):
    top, *deps = LABS[lab]
    files = [f'rtl/{name}.v' for name in [top, *deps]]
    print(f'{action}: {lab} {top}', flush=True)
    if action == 'lint':
        run(shutil.which('verilator') or 'verilator', '--lint-only', '-Wall', '--language', '1364-2005',
            '--top-module', top, *files)
    elif action == 'synth':
        tool = 'yowasp-yosys' if os.name == 'nt' else 'yosys'
        commands = (f"read_verilog {' '.join(files)}; hierarchy -check -top {top}; "
                    f'synth -top {top}; check -assert; stat; write_json build/{lab}.json')
        log = Path(f'build/{lab}.log')
        with log.open('w') as stream:
            try:
                run(tool, '-p', commands, stdout=stream)
            except subprocess.CalledProcessError:
                print(f'See {log} for the synthesis report.')
                raise
    else:
        if lab == '06':  # Attach a real receiver to the bridge in simulation.
            files.extend(['rtl/rgb_dimmer.v', 'rtl/dmx_rx.v'])
        image = f'build/{lab}.vvp'
        trace = f'build/{lab}.vcd'
        run('iverilog', '-g2012', '-I', 'tb', '-s', 'tb', '-o', image,
            f'tb/{top}_tb.v', *files)
        run('vvp', image, *([f'+trace={trace}'] if action != 'test' else []))
        if action == 'wave':
            viewer = shutil.which('gtkwave')
            if not viewer:
                sys.exit(f'Open {trace} in a VCD viewer. Put GTKWave on PATH to use this task.')
            subprocess.run([viewer, trace], check=True)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('action', choices=['test', 'simulate', 'wave', 'lint', 'synth'])
    parser.add_argument('lab', nargs='?', choices=LABS)
    args = parser.parse_args()
    os.chdir(ROOT)
    Path('build').mkdir(exist_ok=True)
    labs = list(LABS) if args.action in ('test', 'lint', 'synth') else ['01']
    for lab in [args.lab] if args.lab else labs:
        check(args.action, lab)


if __name__ == '__main__':
    try:
        main()
    except (OSError, subprocess.SubprocessError) as exc:
        sys.exit(str(exc))
