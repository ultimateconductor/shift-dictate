# Shift Dictate

Hold **Left Shift**, talk, let go. Clean, punctuated text appears wherever your cursor is, in any app on Windows.

A free, open-source push-to-talk dictation tool:

- **Speech-to-text runs locally** on your PC with [Whisper](https://github.com/SYSTRAN/faster-whisper) (on your NVIDIA GPU if you have one). Your voice never leaves your machine.
- **Optional AI cleanup** with Claude (Haiku): fixes grammar and punctuation, removes "um"s and false starts, and handles self-corrections. Only the transcribed text is sent, and it costs a fraction of a cent per dictation with your own Anthropic API key.
- **Left Shift held alone** triggers it. Shift + letter still types capitals normally.
- A **floating pill** shows a live waveform while you talk and a pulse while it works. It never steals focus.
- **Tray icon**: pause, copy last dictation, open history, quit.
- **Starts with Windows**, runs silently in the background.

## Requirements

- Windows 10/11
- Python 3.12 (python.org or the Microsoft Store)
- Optional: NVIDIA GPU for faster, more accurate transcription
- Optional: an [Anthropic API key](https://console.anthropic.com) for cleanup

## Setup

1. Download this repo (green **Code** button > **Download ZIP**) and unzip it somewhere permanent, e.g. `Documents\shift-dictate`.
2. Double-click `1_setup.bat`.
3. *(NVIDIA GPU)* Double-click `2_setup_gpu.bat`.
4. *(Optional)* Paste your Anthropic API key into `api_key.txt`.
5. Double-click `4_start_with_windows.bat`. It starts now and on every login.

The first launch downloads the speech model (~1.6 GB on GPU, ~250 MB on CPU).

## Usage

| Action | How |
|---|---|
| Dictate | Hold Left Shift, talk, let go |
| Pause / quit / history | Orange mic icon in the system tray |
| Custom spellings | Add names/terms to `words.txt`, one per line, then run `restart.bat` |
| See what's happening | `debug_run.bat` (runs with a visible log) |
| Stop auto-start | Win+R > `shell:startup` > delete "Shift Dictate" |

## Privacy

- Audio is processed on your machine. The mic stream is kept open and holds only the last 0.6 s in memory (so your first word isn't clipped); nothing is recorded unless Left Shift is held.
- With an API key, the transcribed text is sent to Anthropic for cleanup. Without one, nothing leaves your PC.
- `api_key.txt`, `words.txt` and `log.txt` (your dictation history) stay local and are git-ignored.

## Notes

- Can't type into apps running as Administrator (Windows restriction).
- Settings (language, sounds, timings, model) are at the top of `dictate.py`.

## License

MIT
