import { Cuis } from "../../src/cuis/cuis";
import { CuisImages } from "../../src/cuis/cuis-images";
import { Drawing, Icon, Picture } from "../../src/cuis/drawing";
import { SuccessfulEvaluation } from "../../src/cuis/evaluation";

export class FakeCuis implements Cuis, CuisImages {
  private lastEvaluatedSource = "";

  // Cuis draws every object with this picture.
  static drawing(picture: string) {
    return new FakeCuis(new Picture(picture));
  }

  constructor(private drawing: Drawing = new Icon()) {
  }

  listeningOnThePortOf() {
    return this;
  }

  async tellDefaultPortTo() {
  }

  async tellBindingsTo() {
  }

  async evaluate(source: string) {
    this.lastEvaluatedSource = source;

    return new SuccessfulEvaluation();
  }

  async drawingOf() {
    return this.drawing;
  }

  lastEvaluation() {
    return this.lastEvaluatedSource;
  }
}
