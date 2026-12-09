import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.save-image" })
export class SaveImageAction extends CuisAction {
  protected source() {
    return "Smalltalk saveImage";
  }
}
