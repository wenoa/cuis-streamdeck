import { Cuis } from "../../src/cuis/cuis";
import { CuisImages } from "../../src/cuis/cuis-images";
import { FailedEvaluation } from "../../src/cuis/evaluation";

export class UnreachableCuis implements Cuis, CuisImages {
  listeningOnThePortOf() {
    return this;
  }

  async tellDefaultPortTo() {
  }

  async evaluate() {
    return new FailedEvaluation();
  }
}
