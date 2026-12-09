import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.browser" })
export class BrowserAction extends CuisAction {
  protected source() {
    return "Smalltalk browse";
  }
}
