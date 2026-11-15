import QtQuick
import qs.Common
import qs.Modules.Plugins
import qs.Widgets

PluginSettings {
  id: root
  pluginId: "cmdBar"

  StyledText {
    width: parent.width
    text: "CMD Bar Settings"
    font.pixelSize: Theme.fontSizeLarge
    font.weight: Font.Bold
    color: Theme.surfaceText
  }

  StringSetting {
    settingKey: "scriptPath"
    label: "Script Path"
    description: "Shell command/script to run. Its stdout is shown on the bar."
    placeholder: "/path/to/script"
    defaultValue: ""
  }

  StringSetting {
    settingKey: "refreshMs"
    label: "Update Frequency"
    description: "How often to re-run the script, in milliseconds"
    placeholder: "5000"
    defaultValue: "5000"
  }

  SliderSetting {
    settingKey: "fontSize"
    label: "Text Size"
    description: "Size of the text shown on the bar"
    defaultValue: Theme.fontSizeMedium
    minimum: 8
    maximum: 32
    unit: "px"
  }
}
