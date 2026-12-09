import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.message-names" })
export class MessageNamesAction extends CuisAction {
  protected source() {
    return "MessageNames open";
  }
}
