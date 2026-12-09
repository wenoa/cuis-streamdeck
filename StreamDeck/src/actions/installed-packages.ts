import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";

@action({ UUID: "studio.wenoa.cuis.installed-packages" })
export class InstalledPackagesAction extends CuisAction {
  protected source() {
    return "CodePackageList open";
  }
}
