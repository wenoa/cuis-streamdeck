import { Drawing } from "./drawing";
import { Evaluation } from "./evaluation";

export interface Cuis {
  evaluate(source: string): Promise<Evaluation>;

  drawingOf(source: string): Promise<Drawing>;
}
