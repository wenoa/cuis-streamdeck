import { Cuis } from "../../src/cuis/cuis";
import { CuisImages } from "../../src/cuis/cuis-images";
import { SuccessfulEvaluation } from "../../src/cuis/evaluation";

export class FakeCuis implements Cuis, CuisImages {
  private lastEvaluatedSource = "";

  listeningOnThePortOf() {
    return this;
  }

  async tellDefaultPortTo() {
  }

  async evaluate(source: string) {
    this.lastEvaluatedSource = source;

    return new SuccessfulEvaluation();
  }

  lastEvaluation() {
    return this.lastEvaluatedSource;
  }
}
