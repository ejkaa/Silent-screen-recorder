# Screen Recorder

This project records everything shown on the screen, including the mouse pointer, and saves it to a video file.

It runs silently: no window, no tray icon, nothing appears while it is recording.

Ideal for recording exam questions on school computers while saving it into your flash drive.

## Initialization

The ffmpeg program is **not** included in this repository (the files are large). To make the recorder work after cloning:

1. Install ffmpeg by running `winget install "FFmpeg (Essentials Build)"` (the **release essentials** build — <https://www.gyan.dev/ffmpeg/builds/>). 
2. Extract it and copy its `bin` folder into `background_files`, so that `background_files\bin\ffmpeg.exe` exists.

## How to use

**To start recording:** double-click the `start_recording.vbs` file.

Nothing will appear on your screen — that is normal. Recording begins immediately. You may notice slight glitching of the cursor. You can now close the file explorer to leave no trace; it will not affect the recording.

**To stop recording:** press `Ctrl + Esc`.

This command will also open the Windows Start menu — that is the clue for you that the recording was saved and closed properly. You can now safely dismount your flash drive.

## Where are the recordings?

Saved inside the `recordings` folder.

Each file is named with the date and time it was made, e.g.

```
record_2026-11-27_17-22-55.mp4
      (YYYY-MM-DD_HH-MM-SS)
```

## Good to know

- **Keep everything together.** `start_recording.vbs` must stay next to the `background_files` folder. If you copy it somewhere else, copy the whole folder, not just one file.
- Works on **Windows only**.
- The **entire** screen is recorded. If you use more than one monitor, all of them are captured in one video.
- Copy-protected video (for example Netflix, Disney+ and some other streaming apps) will show up as a **black area** in the recording. This is a protection built into those apps and cannot be worked around. Everything else records normally.
- You can start a new recording any time after stopping the previous one. Each one becomes its own file.

## If it doesn't seem to work

- **Nothing happens on double-click:** make sure the `background_files` folder is right next to `start_recording.vbs`.
- **To check it is recording:** open the `recordings` folder and watch for a new `record_...` file whose size grows.
- If Windows asks for permission the first time, allow it.
