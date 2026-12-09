import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.full-screen-off" })
export class FullScreenOffAction extends CuisAction {
  protected source() {
    return "Display fullScreenMode: false";
  }
}
