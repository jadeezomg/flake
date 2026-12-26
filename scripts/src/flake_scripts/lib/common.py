"""Shared path helpers and Rich-backed CLI output for flake_scripts."""

from __future__ import annotations

import os
import socket
import sys
from datetime import datetime
from pathlib import Path

from rich import box
from rich.console import Console
from rich.rule import Rule
from rich.table import Table
from rich.theme import Theme

from flake_scripts.lib.palette import rich_theme_styles

_THEME = Theme(rich_theme_styles())

console = Console(theme=_THEME)
console_err = Console(theme=_THEME, stderr=True)


def resolve_flake_root(
    explicit: Path | None = None, *, anchor: Path | None = None
) -> Path:
    """Resolve flake root: explicit arg, $FLAKE, cwd walk-up, optional anchor file walk-up, then ~/git/flake."""
    if explicit is not None:
        return explicit.resolve()
    env = os.environ.get("FLAKE")
    if env:
        return Path(env).resolve()
    start = anchor.resolve() if anchor is not None else Path.cwd()
    for parent in [start, *start.parents]:
        if (parent / "flake.nix").is_file():
            return parent
    return (Path.home() / "git" / "flake").resolve()


def host_is_darwin() -> bool:
    """True on a macOS host."""
    return sys.platform == "darwin"


def active_host() -> str | None:
    """Return the active flake host from .flake-host, else the hostname."""
    marker = resolve_flake_root() / ".flake-host"
    if marker.is_file():
        try:
            value = marker.read_text().strip()
        except OSError:
            value = ""
        if value:
            return value
    hostname = socket.gethostname().lower()
    for name in ("framework", "desktop", "mini", "caya"):
        if name in hostname:
            return name
    return None


def host_is_nixos() -> bool:
    """True when this machine is NixOS Linux (/etc/NIXOS or ID=nixos in /etc/os-release)."""
    if Path("/etc/NIXOS").exists():
        return True
    release = Path("/etc/os-release")
    if not release.is_file():
        return False
    try:
        for line in release.read_text().splitlines():
            if line.startswith("ID="):
                return line.split("=", 1)[1].strip().strip('"') == "nixos"
    except OSError:
        return False
    return False


def xdg_config_home() -> Path:
    xdg = os.environ.get("XDG_CONFIG_HOME")
    if xdg:
        return Path(xdg).resolve()
    return (Path.home() / ".config").resolve()


def xdg_state_home() -> Path:
    xdg = os.environ.get("XDG_STATE_HOME")
    if xdg:
        return Path(xdg).resolve()
    return (Path.home() / ".local/state").resolve()


def is_path_under(path: Path, parent: Path) -> bool:
    try:
        path.resolve().relative_to(parent.resolve())
        return True
    except ValueError:
        return False


def format_mtime(path: Path) -> str:
    try:
        return datetime.fromtimestamp(path.stat().st_mtime).strftime(
            "%Y-%m-%d %H:%M:%S"
        )
    except OSError:
        return "(unknown)"


def rule(title: str, *, stderr: bool = False) -> None:
    (console_err if stderr else console).print(Rule(title, style="title"))


def ok(msg: str, *, stderr: bool = False) -> None:
    (console_err if stderr else console).print(f"[ok]✓[/] {msg}")


def bad(msg: str, *, stderr: bool = False) -> None:
    (console_err if stderr else console).print(f"[bad]✗[/] {msg}")


def warn(msg: str, *, stderr: bool = False) -> None:
    (console_err if stderr else console).print(f"[warn]⚠[/] {msg}")


def info(msg: str, *, stderr: bool = False) -> None:
    (console_err if stderr else console).print(f"[info]▪[/] {msg}")


def dim(msg: str, *, stderr: bool = False) -> None:
    (console_err if stderr else console).print(f"[dim]{msg}[/]")


def dim_lines(*lines: str, stderr: bool = True) -> None:
    c = console_err if stderr else console
    for line in lines:
        c.print(f"[dim]{line}[/]")


def symlink_has_store_hop(path: Path) -> bool:
    """True when the immediate symlink target goes through home-manager-files."""
    if not path.is_symlink():
        return False
    return "home-manager-files" in os.readlink(path)


def print_dir_symlink_audit(config_dir: Path) -> int:
    """Print a compact table of entries under config_dir. Return count of issues."""
    dim(f"Checking {config_dir}/")
    if not config_dir.is_dir():
        bad(f"{config_dir} directory does not exist")
        return 0
    entries = sorted(config_dir.iterdir(), key=lambda p: p.name)
    if not entries:
        dim("  (empty directory)")
        return 0
    table = Table(show_header=True, box=box.SIMPLE, pad_edge=False)
    table.add_column("Name", style="tbl_name", header_style="tbl_header")
    table.add_column("Status", header_style="tbl_header")
    table.add_column("Detail", style="tbl_detail", header_style="tbl_header")
    issues = 0
    for path in entries:
        name = path.name
        if path.is_symlink():
            raw = os.readlink(path)
            target = path.resolve()
            if symlink_has_store_hop(path):
                issues += 1
                table.add_row(
                    name,
                    "[warn]store hop[/]",
                    f"{raw} → {target} [dim](run just switch-fast)[/]",
                )
            elif target.is_file() or target.is_dir():
                table.add_row(name, "[ok]symlink[/]", str(target))
            else:
                issues += 1
                table.add_row(
                    name, "[bad]symlink[/]", f"{target} [bad](missing target)[/]"
                )
        elif path.is_file():
            issues += 1
            if ".backup" in name:
                table.add_row(name, "[warn]stale file[/]", "remove; expected symlink")
            else:
                table.add_row(name, "[bad]regular file[/]", "expected symlink")
        else:
            table.add_row(name, "[dim]other[/]", "")
    console.print(table)
    return issues
