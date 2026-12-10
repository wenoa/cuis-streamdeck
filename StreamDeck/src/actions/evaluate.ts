import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";
import { IncompleteCode } from "./key-code";
import { KeySettings } from "./key-settings";

type EvaluateSettings = KeySettings & {
  source?: string;
};

@action({ UUID: "studio.wenoa.cuis.evaluate" })
export class EvaluateAction extends CuisAction<EvaluateSettings> {
  protected source({ source = "" }: EvaluateSettings) {
    return source;
  }

  protected override codeOf(settings: EvaluateSettings) {
    return this.source(settings).trim() === "" ? new IncompleteCode() : super.codeOf(settings);
  }
}
