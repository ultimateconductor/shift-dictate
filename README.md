# Shift Dictate

Hold **Left Shift**, talk, let go. Clean, punctuated text appears wherever your cursor is, in any app.

A free, open-source push-to-talk dictation tool for **Windows** and **macOS (beta)**:

- **Speech-to-text runs locally** on your computer with Whisper. Your voice never leaves your machine.
  - Windows: [faster-whisper](https://github.com/SYSTRAN/faster-whisper) on your NVIDIA GPU (or CPU)
  - Mac: [MLX Whisper](https://github.com/ml-explore/mlx-examples) on Apple Silicon (faster-whisper on Intel Macs)
- **Optional AI cleanup** with Claude (Haiku): fixes grammar and punctuation, removes "um"s and false starts, and handles self-corrections. Only the transcribed text is sent, and it costs a fraction of a cent per dictation with your own Anthropic API key.
- **Left Shift held alone** triggers it. Shift + letter still types capitals normally.
- A **floating pill** shows a live waveform while you talk and a pulse while it works. It never steals focus.
- **Tray / menu bar icon**: pause, copy last dictation, open history, quit.
- **Starts at login**, runs quietly in the background.

## Download

Green **Code** button > **Download ZIP**, then unzip it somewhere permanent (e.g. `Documents`). Use the `windows` or `mac` folder.

## Windows setup

Requirements: Windows 10/11, Python 3.12 (python.org or Microsoft Store). Optional: NVIDIA GPU.

1. In the `windows` folder, double-click `1_setup.bat`.
2. *(NVIDIA GPU)* Double-click `2_setup_gpu.bat`.
3. *(Optional)* Paste your Anthropic API key into `api_key.txt`.
4. Double-click `4_start_with_windows.bat`. It starts now and on every login.

| Action | How |
|---|---|
| Pause / quit / history | Orange mic icon in the system tray |
| After editing `api_key.txt` | `restart.bat` |
| Troubleshoot | `debug_run.bat` (visible log) |
| Stop auto-start | Win+R > `shell:startup` > delete "Shift Dictate" |

## Mac setup (beta)

Requirements: macOS 13+, Python 3.10+ ([python.org](https://www.python.org/downloads/macos/) or Homebrew). Apple Silicon recommended.

1. Open **Terminal**, type `bash ` (with a space), drag `mac/setup.sh` into the window, press Return.
2. When macOS asks, allow **Shift Dictate** for **Microphone**, **Input Monitoring** and **Accessibility** (System Settings > Privacy & Security). If it isn't listed, click **+** and pick `mac/Shift Dictate.app`.
3. Click 🎙 in the menu bar > **Restart**.
4. *(Optional)* Paste your Anthropic API key into `mac/api_key.txt`, then 🎙 > **Restart**.

To remove it: `bash mac/uninstall.sh`, then delete the folder.

Mac notes: the pasting shortcut assumes a QWERTY-style layout. The mic indicator (orange dot) stays on because the app keeps a 0.6-second buffer so your first word isn't clipped. The Mac version is new and hasn't been widely tested, so please open an issue if something breaks.

## Teach it your words

Pick **Teach a word** from the tray / menu bar icon (on Windows, just click the icon). Add a name it should recognise, or a correction for something it keeps mishearing. It applies from your next dictation, with no restart and no API key needed.

**Open dictionary** opens `words.txt`, where you can edit entries directly, one per line:

```
Kubernetes
cooper netties => Kubernetes
```

## Phantom words

Whisper tends to invent "Thank you" when it's given near-silence. Shift Dictate checks for real voice first, and only accepts stock phrases like that when they're about as loud as you normally speak.

## Privacy

- Audio is processed on your machine. The mic stream holds only the last 0.6 s in memory; nothing is recorded unless Left Shift is held.
- With an API key, the transcribed text is sent to Anthropic for cleanup. Without one, nothing leaves your computer.
- `api_key.txt`, `words.txt` and `log.txt` (your dictation history) stay local and are git-ignored.

## Notes

- Windows: can't type into apps running as Administrator.
- Settings (language, sounds, timings, model) are at the top of `dictate.py` / `dictate_mac.py`.

## License

MIT
