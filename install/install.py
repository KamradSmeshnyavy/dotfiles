#!/usr/bin/env python3
""" """

import os
import platform
import subprocess
import sys
from pathlib import Path

# color codes
COLOR_INFO = "\033[38;2;166;227;161m"  # #a6e3a1
COLOR_ERROR = "\033[38;2;243;139;168m"  # #f38ba8
COLOR_WARNING = "\033[93m"  # yellow
COLOR_RESET = "\033[0m"


def get_repo_root():
    return Path(__file__).resolve().parent.parent


def run_command(cmd, shell=False, cwd=None):
    try:
        if isinstance(cmd, list):
            print(
                f"{COLOR_INFO}[INFO]{COLOR_RESET} Executing: {
                    ' '.join(str(c) for c in cmd)
                }"
            )
        else:
            print(f"{COLOR_INFO}[INFO]{COLOR_RESET} Executing: {cmd}")

        result = subprocess.run(
            cmd, shell=shell, check=True, cwd=cwd or get_repo_root()
        )
        return result.returncode == 0
    except subprocess.CalledProcessError as e:
        print(
            f"{COLOR_ERROR}[ERROR]{COLOR_RESET} Command failed (return code: {
                e.returncode
            }): {e}"
        )
        return False
    except FileNotFoundError:
        print(
            f"{COLOR_ERROR}[ERROR]{COLOR_RESET} Command not found: {
                cmd[0] if isinstance(cmd, list) else cmd
            }"
        )
        return False


def sync_git_submodules():
    """同步和更新git子模块"""
    print(f"{COLOR_INFO}[INFO]{COLOR_RESET} Syncing git submodules...")

    repo_root = get_repo_root()
    # 同步子模块
    cmd1 = [
        "git",
        "-C",
        str(repo_root),
        "submodule",
        "sync",
        "--quiet",
        "--recursive",
    ]
    if not run_command(cmd1):
        print(f"{COLOR_WARNING}[WARNING]{COLOR_RESET} Git submodule sync failed")
        return False

    # 更新子模块
    cmd2 = [
        "git",
        "-C",
        str(repo_root),
        "submodule",
        "update",
        "--init",
        "--recursive",
        ".dotbot",
    ]
    if not run_command(cmd2):
        print(f"{COLOR_WARNING}[WARNING]{COLOR_RESET} Git submodule update failed")
        return False

    return True


def find_python():
    python_commands = ["python3", "python", "python2"]

    for cmd in python_commands:
        try:
            result = subprocess.run(
                [cmd, "-V"], capture_output=True, text=True, check=True
            )
            if result.returncode == 0:
                print(
                    f"{COLOR_INFO}[INFO]{COLOR_RESET} Found Python interpreter: {cmd}"
                )
                return cmd
        except (subprocess.CalledProcessError, FileNotFoundError):
            continue

    return None


def run_dotbot(config_file):
    repo_root = get_repo_root()
    dotbot_dir = repo_root / ".dotbot"
    dotbot_bin = dotbot_dir / "bin" / "dotbot"

    if not dotbot_bin.exists():
        print(
            f"{COLOR_ERROR}[ERROR]{COLOR_RESET} dotbot executable not found: {
                dotbot_bin
            }"
        )
        return False

    python_cmd = find_python()
    if not python_cmd:
        print(f"{COLOR_ERROR}[ERROR]{COLOR_RESET} Python interpreter not found")
        return False

    config_path = Path(config_file)
    if not config_path.is_absolute():
        config_path = repo_root / "install" / config_file

    cmd = [
        python_cmd,
        str(dotbot_bin),
        "-d",
        str(repo_root),
        "-c",
        str(config_path),
    ] + sys.argv[1:]

    # Dotbot выполняет `if` и `shell` через $SHELL. В nushell `[ … ]` — просто список: условие всегда верно, а `||` —
    # ошибка; команды конфига написаны для POSIX sh.
    if os.name != "nt":
        os.environ["SHELL"] = "/bin/sh"

    return run_command(cmd)


def install_unix():
    if not sync_git_submodules():
        return False

    return run_dotbot("install.conf.yaml")


def main():
    print(f"{COLOR_INFO}[INFO]{COLOR_RESET} Unified dotfiles installer")
    print(f"{COLOR_INFO}[INFO]{COLOR_RESET} " + "=" * 40)

    system = platform.system().lower()
    print(f"{COLOR_INFO}[INFO]{COLOR_RESET} Detected operating system: {system}")

    success = install_unix()

    if success:
        print(f"{COLOR_INFO}[INFO]{COLOR_RESET} Installation completed successfully!")
    else:
        print(f"{COLOR_ERROR}[ERROR]{COLOR_RESET} Installation failed!")
        sys.exit(1)


if __name__ == "__main__":
    main()
