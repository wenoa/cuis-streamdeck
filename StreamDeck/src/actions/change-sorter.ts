import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.change-sorter" })
export class ChangeSorterAction extends CuisAction {
  protected source() {
    return "ChangeSorter open";
  }
}
