import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.set-code-author" })
export class SetCodeAuthorAction extends CuisAction {
  protected source() {
    return "Utilities setAuthor";
  }
}
