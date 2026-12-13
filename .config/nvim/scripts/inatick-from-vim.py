#!/usr/bin/env python3
"""Generate lua/inatick/groups.lua from the highlight groups terminal Vim uses.

Terminal Vim shows the inatick colorscheme through its cterm attributes: colour
numbers that iTerm2 turns into colours. Neovim (with 'termguicolors', which
NvChad turns on) sends 24-bit colours instead. This script starts Vim in a
pseudo-terminal, with ~/.vimrc, exactly as it starts in iTerm2, reads every
highlight group, and writes each one as the 24-bit colour iTerm2 draws for it.

Re-run it after changing ~/.vim/colors/inatick.vim or the iTerm2 profile:

    python3 ~/.config/nvim/scripts/inatick-from-vim.py

How iTerm2 draws a colour number, for the "InATick Iosevka" profile with
iTerm2's default "Use P3 as default color space":

- 0-15 are the profile's ANSI colours. iTerm2 stores them as calibrated RGB
  and draws them in Display P3; ANSI_P3 holds them converted to Display P3.
- 16-255 are the xterm palette, drawn in Display P3.
- 24-bit colours are drawn in Display P3 too, so the same values look the same.
- Bold text in colours 0-7 is drawn in the bright colour (8-15). After reverse
  video it is the colour drawn as the text that is brightened.
- Bold text in the default colour uses the profile's bold colour. Groups with
  no colour stay without one, so iTerm2 does that itself in Neovim too.
"""

import json
import os
import subprocess
import sys
import tempfile

CONFIG = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUTPUT = os.path.join(CONFIG, "lua", "inatick", "groups.lua")

# Profile ANSI colours 0-15, converted from calibrated RGB to Display P3.
ANSI_P3 = [
    "#000000", "#B93119", "#52BF37", "#C7C43E", "#0D24BF", "#BA3EC1", "#54C2C6", "#C7C7C7",
    "#686868", "#F0776D", "#8DF77A", "#FEFC7F", "#6A71F7", "#F07FF8", "#8EFAFD", "#FFFFFF",
]

# Groups airline creates and recreates as it draws; Neovim's statusline is NvChad's.
SKIP_PREFIXES = ("airline_",)

# Sourced with --cmd, before ~/.vimrc, while 'compatible' is still set: no \ continuation lines.
DUMP_VIM = r"""
function! s:Dump() abort
  try
    call writefile([json_encode({'t_Co': &t_Co, 'termguicolors': &termguicolors, 'colors_name': get(g:, 'colors_name', ''), 'groups': hlget()})], $INATICK_DUMP)
  catch
    call writefile([v:exception], $INATICK_DUMP . '.err')
  finally
    qa!
  endtry
endfunction
autocmd VimEnter * call timer_start(500, {-> s:Dump()})
"""


def xterm_hex(n):
    if n < 16:
        return ANSI_P3[n]
    if n < 232:
        n -= 16
        level = lambda i: 0 if i == 0 else i * 40 + 55
        return "#%02X%02X%02X" % (level(n // 36), level(n % 36 // 6), level(n % 6))
    grey = (n - 232) * 10 + 8
    return "#%02X%02X%02X" % (grey, grey, grey)


def dump_vim():
    with tempfile.TemporaryDirectory() as tmp:
        script = os.path.join(tmp, "dump.vim")
        out = os.path.join(tmp, "hl.json")
        with open(script, "w") as f:
            f.write(DUMP_VIM)
        env = dict(os.environ, TERM="xterm-256color", INATICK_DUMP=out)
        # script(1) gives Vim a terminal, so it starts as it does in iTerm2. Its
        # input stays open until Vim quits: at end of input script(1) types ^D.
        vim = subprocess.Popen(["script", "-q", "/dev/null", "vim", "--cmd", "source " + script],
                               env=env, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL,
                               stderr=subprocess.DEVNULL)
        try:
            vim.wait(timeout=60)
        finally:
            vim.kill()
            vim.stdin.close()
        if os.path.exists(out + ".err"):
            with open(out + ".err") as f:
                sys.exit("Vim failed to list its highlight groups: " + f.read())
        with open(out) as f:
            dump = json.load(f)
    if dump["t_Co"] != "256" or dump["termguicolors"] or dump["colors_name"] != "inatick":
        sys.exit("Vim did not start with inatick in 256 colours: %r" %
                 {k: v for k, v in dump.items() if k != "groups"})
    return dump["groups"]


def convert(group):
    """The Neovim highlight spec that looks like this Vim group does in iTerm2."""
    if "linksto" in group:
        return {"link": group["linksto"]}
    attrs = {a: True for a, on in group.get("cterm", {}).items() if on}
    if attrs.pop("inverse", False):
        attrs["reverse"] = True
    fg = int(group["ctermfg"]) if "ctermfg" in group else None
    bg = int(group["ctermbg"]) if "ctermbg" in group else None

    spec = dict(attrs)
    # xterm-256color's standout is reverse video.
    swapped = attrs.get("reverse") or attrs.get("standout")
    bright = lambda n: n + 8 if attrs.get("bold") and n is not None and n < 8 else n
    shown_fg, shown_bg = (fg, bright(bg)) if swapped else (bright(fg), bg)
    if shown_fg is not None:
        spec["fg"] = xterm_hex(shown_fg)
    if shown_bg is not None:
        spec["bg"] = xterm_hex(shown_bg)
    # The same cterm values, for Neovim without 'termguicolors'.
    if fg is not None:
        spec["ctermfg"] = fg
    if bg is not None:
        spec["ctermbg"] = bg
    if attrs:
        spec["cterm"] = dict(attrs)
    return spec


def lua(value):
    if isinstance(value, bool):
        return "true" if value else "false"
    if isinstance(value, int):
        return str(value)
    if isinstance(value, str):
        return json.dumps(value)
    order = ["link", "fg", "bg", "bold", "italic", "underline", "reverse", "standout",
             "ctermfg", "ctermbg", "cterm"]
    keys = sorted(value, key=lambda k: (order.index(k) if k in order else len(order), k))
    return "{ " + ", ".join("%s = %s" % (k, lua(value[k])) for k in keys) + " }" if keys else "{}"


def main():
    groups = sorted((g for g in dump_vim() if not g["name"].startswith(SKIP_PREFIXES)),
                    key=lambda g: g["name"])
    lines = [
        "-- Generated by scripts/inatick-from-vim.py from terminal Vim's highlight groups.",
        "-- Do not edit: change ~/.vim/colors/inatick.vim and run the script again.",
        "return {",
    ]
    lines += ["  %s = %s," % (g["name"], lua(convert(g))) for g in groups]
    lines.append("}")
    os.makedirs(os.path.dirname(OUTPUT), exist_ok=True)
    with open(OUTPUT, "w") as f:
        f.write("\n".join(lines) + "\n")
    print("Wrote %d groups to %s" % (len(groups), OUTPUT))


if __name__ == "__main__":
    main()
