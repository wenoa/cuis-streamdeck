import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.text-editor" })
export class TextEditorAction extends CuisAction {
  protected source() {
    return "TextEditor open";
  }
}
