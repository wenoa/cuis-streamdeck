import { Drawing } from "./drawing";
import { Evaluation } from "./evaluation";
import { KeySettingsPanel } from "./key-settings-panel";

export interface Cuis {
  evaluate(source: string): Promise<Evaluation>;

  drawingOf(source: string): Promise<Drawing>;

  tellBindingsTo(panel: KeySettingsPanel): Promise<void>;
}
