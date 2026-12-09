import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.workspace" })
export class WorkspaceAction extends CuisAction {
  protected source() {
    return "Workspace open";
  }
}
