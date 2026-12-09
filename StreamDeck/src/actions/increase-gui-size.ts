import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.increase-gui-size" })
export class IncreaseGuiSizeAction extends CuisAction {
  protected source() {
    return "Theme setDefaultFontSize: (FontFamily defaultPointSize + 1 min: 40)";
  }
}
