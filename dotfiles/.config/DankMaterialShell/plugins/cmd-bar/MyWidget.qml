import QtQuick
import Quickshell
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Widgets
import qs.Modules.Plugins

PluginComponent {
  id: root

  // Configured from the widget's settings panel
  property string scriptPath: pluginData.scriptPath ?? ""

  // How often to re-run the script (ms), configurable from the settings panel
  property int refreshMs: {
    var parsed = parseInt(pluginData.refreshMs)
    return isNaN(parsed) || parsed <= 0 ? 5000 : parsed
  }

  // Display text (single line)
  property string outText: "…"

  // Text size, configurable from the widget's settings panel
  property int fontSize: pluginData.fontSize || Theme.fontSizeMedium

  // Run the script and capture stdout
  Process {
    id: proc
    command: ["sh", "-c", scriptPath]
    running: false

    property bool gotStdout: false
    property string lastStderr: ""

    stdout: StdioCollector {
      onStreamFinished: {
        // this.text is whatever the script wrote to stdout
        // since your output is one line, we just trim it
        var t = (this.text ?? "").trim()
        console.log("hoursdisplay stdout:", JSON.stringify(t))
        proc.gotStdout = t.length > 0
        if (t.length > 0) root.outText = t
      }
    }

    stderr: StdioCollector {
      onStreamFinished: {
        var e = (this.text ?? "").trim()
        proc.lastStderr = e
        if (e.length > 0) console.log("hoursdisplay stderr:", JSON.stringify(e))
        // Only fall back to stderr if the script gave us nothing on stdout,
        // otherwise a constant warning/trace line here permanently clobbers
        // the real (changing) output.
        if (e.length > 0 && !proc.gotStdout) root.outText = e
      }
    }

    onExited: (exitCode, exitStatus) => {
      console.log("hoursdisplay exited", exitCode, exitStatus)
      // Nothing on either stream this run: hide the widget entirely
      // instead of showing an empty/stale pill.
      if (proc.gotStdout || proc.lastStderr.length > 0) {
        root.clearVisibilityOverride()
      } else {
        root.setVisibilityOverride(false)
      }
    }
  }

  function runScript() {
    if (scriptPath.trim().length === 0) {
      root.outText = "Script missing"
      root.clearVisibilityOverride()
      return
    }
    proc.running = false
    proc.running = true
  }

  Timer {
    interval: refreshMs
    running: true
    repeat: true
    onTriggered: root.runScript()
  }

  onScriptPathChanged: runScript()

  // Kick off immediately
  Component.onCompleted: runScript()

  // How it shows on the bar
  horizontalBarPill: Component {
    Text {
      text: root.outText
      elide: Text.ElideRight
      maximumLineCount: 1
      horizontalAlignment: Text.AlignHCenter
      verticalAlignment: Text.AlignVCenter
      font.pixelSize: root.fontSize
      color: Theme.surfaceText
    }
  }

  verticalBarPill: Component {
    Text {
      text: root.outText
      elide: Text.ElideRight
      horizontalAlignment: Text.AlignHCenter
      verticalAlignment: Text.AlignVCenter
      maximumLineCount: 1
      font.pixelSize: root.fontSize
      color: Theme.surfaceText
    }
  }
}

