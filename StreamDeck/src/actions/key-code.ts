import { KeyDownEvent } from "@elgato/streamdeck";
import { Cuis } from "../cuis/cuis";

type KeyAction = KeyDownEvent["action"];

// What a key sends to Cuis when it is pressed.
export interface KeyCode {
  pressOn(key: KeyAction, cuis: Cuis): Promise<void>;
}

export class SmalltalkCode implements KeyCode {
  constructor(private source: string) {
  }

  async pressOn(key: KeyAction, cuis: Cuis) {
    const evaluation = await cuis.evaluate(this.source);

    await evaluation.showOn(key);
  }
}

// A key with a field left blank doesn't talk to Cuis.
export class IncompleteCode implements KeyCode {
  async pressOn(key: KeyAction) {
    await key.showAlert();
  }
}
