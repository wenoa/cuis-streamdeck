import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.decrease-gui-size" })
export class DecreaseGuiSizeAction extends CuisAction {
  protected source() {
    return "Theme setDefaultFontSize: (FontFamily defaultPointSize - 1 max: 6)";
  }
}
