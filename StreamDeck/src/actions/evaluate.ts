import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";
import { IncompleteCode } from "./key-code";

type EvaluateSettings = {
  source?: string;
};

@action({ UUID: "studio.wenoa.cuis.evaluate" })
export class EvaluateAction extends CuisAction<EvaluateSettings> {
  protected source({ source = "" }: EvaluateSettings) {
    return source;
  }

  protected override codeOf(settings: EvaluateSettings) {
    return this.source(settings) === "" ? new IncompleteCode() : super.codeOf(settings);
  }
}
