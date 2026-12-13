"""Copper Dusk tabs with one CPU and RAM status at the bottom right."""

from pathlib import Path

from kitty.fast_data_types import add_timer, get_boss, remove_timer
from kitty.tab_bar import as_rgb, draw_tab_with_powerline

_previous = None
_cpu = None
_ram = None
_timer = None


def _sample_system():
    global _previous, _cpu, _ram
    try:
        with Path('/proc/stat').open() as stats:
            fields = stats.readline().split()
        values = [int(value) for value in fields[1:9]]
        total, idle = sum(values), values[3] + values[4]
        if _previous is not None:
            elapsed = total - _previous[0]
            if elapsed > 0:
                _cpu = round(max(0, min(100, 100 * (elapsed - idle + _previous[1]) / elapsed)))
        _previous = total, idle
    except (OSError, ValueError, IndexError):
        _previous, _cpu = None, None
    try:
        memory = {}
        for line in Path('/proc/meminfo').read_text().splitlines():
            key, value = line.split(':', 1)
            memory[key] = int(value.split()[0])
        # Available memory includes reclaimable cache, unlike MemFree.
        _ram = round(max(0, min(100, 100 * (1 - memory['MemAvailable'] / memory['MemTotal']))))
    except (OSError, ValueError, KeyError, ZeroDivisionError, IndexError):
        _ram = None


def _refresh(_timer_id):
    previous = _cpu, _ram
    _sample_system()
    if previous == (_cpu, _ram):
        return
    for manager in get_boss().os_window_map.values():
        manager.mark_tab_bar_dirty()


def _pixel_meter(usage):
    if usage is None:
        return '░░░░░░  --%'
    steps = round(usage * 12 / 100)
    full, half = divmod(steps, 2)
    bar = '█' * full + ('▌' if half else '')
    bar += '░' * (6 - full - half)
    return f'{bar} {usage:3d}%'


def draw_tab(draw_data, screen, tab, before, max_title_length, index, is_last, extra_data):
    global _timer
    if _timer is None:
        # A config reload replaces this module; retire its previous timer.
        boss = get_boss()
        old_timer = getattr(boss, '_copper_dusk_status_timer', None)
        if old_timer is not None:
            remove_timer(old_timer)
        _sample_system()
        _timer = add_timer(_refresh, 2.0, True)
        boss._copper_dusk_status_timer = _timer

    if not is_last:
        return draw_tab_with_powerline(
            draw_data, screen, tab, before, max_title_length, index, is_last, extra_data
        )
    status = f' CPU {_pixel_meter(_cpu)}  RAM {_pixel_meter(_ram)} '
    status_start = screen.columns - len(status)
    # Leave a gap before the status whenever the final tab has enough room.
    available = status_start - before - 2
    if is_last and available >= 4:
        max_title_length = min(max_title_length, available)
    end = draw_tab_with_powerline(
        draw_data, screen, tab, before, max_title_length, index, is_last, extra_data
    )
    # Layout passes measure only tabs. On narrow windows, prefer readable tabs.
    if is_last and not extra_data.for_layout and end < status_start:
        screen.cursor.bg = as_rgb(int(draw_data.default_bg))
        screen.cursor.fg = as_rgb(0xE99B54)
        screen.cursor.bold = False
        screen.cursor.italic = False
        screen.draw(' ' * (status_start - screen.cursor.x))
        screen.draw(status)
    return end
