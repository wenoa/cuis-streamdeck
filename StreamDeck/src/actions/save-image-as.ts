import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.save-image-as" })
export class SaveImageAsAction extends CuisAction {
  protected source() {
    return "Smalltalk saveAs";
  }
}
