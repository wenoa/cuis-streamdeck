import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.test-runner" })
export class TestRunnerAction extends CuisAction {
  protected source() {
    return "TestRunner open";
  }
}
