import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.transcript" })
export class TranscriptAction extends CuisAction {
  protected source() {
    return "Transcript open";
  }
}
