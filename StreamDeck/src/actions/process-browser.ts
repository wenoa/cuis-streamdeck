import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.process-browser" })
export class ProcessBrowserAction extends CuisAction {
  protected source() {
    return "ProcessBrowser open";
  }
}
