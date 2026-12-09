import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.save-image-and-quit" })
export class SaveImageAndQuitAction extends CuisAction {
  protected source() {
    return "Smalltalk saveAndQuit";
  }
}
