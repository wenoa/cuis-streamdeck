import { KeyDownEvent } from "@elgato/streamdeck";

export interface Evaluation {
  showOn(key: KeyDownEvent["action"]): Promise<void>;

  // What the key does next only happens when Cuis evaluated its code.
  whenSucceeded(nextStep: () => Promise<void>): Promise<void>;
}

export class SuccessfulEvaluation implements Evaluation {
  async showOn() {
  }

  async whenSucceeded(nextStep: () => Promise<void>) {
    await nextStep();
  }
}

export class FailedEvaluation implements Evaluation {
  async showOn(key: KeyDownEvent["action"]) {
    await key.showAlert();
  }

  async whenSucceeded() {
  }
}
