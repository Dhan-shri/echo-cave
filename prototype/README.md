# Echo Cave web prototype

A playable web copy of the Flutter app's design, for trying Echo Cave on any
phone without installing anything. Open `index.html` from a web server (it
loads `voice.json` and `voice.mp3` next to it).

Goonj's voice is recorded ahead of time, because many in-app browsers on
Android have no speech engine. To record it again after changing lines:

```sh
npm install jsdom
node list_lines.js index.html lines.json         # every sentence Goonj says
pip install piper-tts                             # offline text to speech
python build_voice.py en-us-amy-low.onnx lines.json .
```

The voice model is `voice-en-us-amy-low` from the Piper project's v0.0.2
release on GitHub.
