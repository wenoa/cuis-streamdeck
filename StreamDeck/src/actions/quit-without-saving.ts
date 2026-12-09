import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.quit-without-saving" })
export class QuitWithoutSavingAction extends CuisAction {
  protected source() {
    return "TheWorldMenu quit";
  }
}
