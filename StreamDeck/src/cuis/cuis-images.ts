import { KeySettings } from "../actions/key-settings";
import { Cuis } from "./cuis";
import { KeySettingsPanel } from "./key-settings-panel";

export interface CuisImages {
  listeningOnThePortOf(settings: KeySettings): Cuis;

  tellDefaultPortTo(panel: KeySettingsPanel): Promise<void>;
}
