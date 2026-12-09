import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.full-screen-on" })
export class FullScreenOnAction extends CuisAction {
  protected source() {
    return "Display fullScreenMode: true";
  }
}
