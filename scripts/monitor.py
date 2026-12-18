#!/usr/bin/env python3
import argparse
import os
import re
import subprocess
import sys
from dataclasses import dataclass, field


@dataclass
class Output:
    name: str
    connected: bool
    modes: list[str] = field(default_factory=list)

    @property
    def is_panel(self):
        return self.name.startswith("eDP")

    def best_mode(self):
        # xrandr --auto takes the preferred mode's own rate, which can be below the monitor's maximum.
        preferred = next((line for line in self.modes if "+" in line), self.modes[0])
        mode, *rates = re.sub(r"[*+]", " ", preferred).split()
        return mode, max(rates, key=float)


def read_outputs():
    outputs = []
    for line in subprocess.check_output(["xrandr"], text=True).splitlines():
        if line.startswith(" "):
            outputs[-1].modes.append(line)
        elif not line.startswith("Screen"):
            name, status, *_ = line.split()
            outputs.append(Output(name, status == "connected"))
    return outputs


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("layout", choices=["internal", "external", "both"])
    layout = parser.parse_args().layout

    # DISPLAY falls back to :0 so a blank screen can be fixed from a TTY or ssh session.
    os.environ.setdefault("DISPLAY", ":0")

    outputs = read_outputs()
    internal = next((o for o in outputs if o.connected and o.is_panel), None)
    external = next((o for o in outputs if o.connected and not o.is_panel), None)

    if layout != "external" and not internal:
        sys.exit("no internal panel found")
    if layout != "internal" and not external:
        sys.exit("no external monitor connected")

    args = []
    for output in outputs:
        args += ["--output", output.name]
        if output is external and layout != "internal":
            mode, rate = output.best_mode()
            args += ["--primary", "--mode", mode, "--rate", rate]
        elif output is internal and layout == "internal":
            args += ["--primary", "--auto"]
        elif output is internal and layout == "both":
            args += ["--auto", "--below", external.name]
        else:
            # Unplugged outputs stay allocated until turned off, leaving windows on a screen that is gone.
            args.append("--off")

    subprocess.run(["xrandr", *args], check=True)


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as error:
        sys.exit(error.returncode)
