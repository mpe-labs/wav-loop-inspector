# MPE Labs WAV Loop Inspector

View a WAV's embedded loop markers alongside the loop Godot actually imported. The add-on reads one selected file at a time in the editor.

## Install

1. Copy the `addons` folder into your Godot project.
2. Open **Project > Project Settings > Plugins** and enable **MPE Labs WAV Loop Inspector**.
3. Select one imported WAV in the **FileSystem** dock.
4. Open **Project > Tools > Inspect Selected WAV Loop**.

## Read the result

Compare the milliseconds when Godot imports at a different sample rate. In a Godot 4.7.2 test, a source loop at 10–30 ms stayed at 10–30 ms after resampling from 48 kHz to 24 kHz with **Detect From WAV**. Keeping the same frame numbers in **Forward** mode shifted the imported loop to 20–60 ms.

The dialog displays marker positions, loop direction, sample rates and the imported codec. The imported values come from the cached resource. Reimport the WAV after changing its settings, then reopen the dialog.

Tested in the Godot 4.7.2 headless editor. The add-on reads WAVs and imported resources locally.
