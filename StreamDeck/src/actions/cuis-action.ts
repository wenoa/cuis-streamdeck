import { KeyDownEvent, SingletonAction } from "@elgato/streamdeck";
import { JsonObject } from "@elgato/utils";
import { Cuis } from "../cuis/cuis";
import { KeyCode, SmalltalkCode } from "./key-code";

export abstract class CuisAction<TSettings extends JsonObject = JsonObject> extends SingletonAction<TSettings> {
  constructor(private cuis: Cuis) {
    super();
  }

  override async onKeyDown({ action, payload }: KeyDownEvent<TSettings>) {
    await this.codeOf(payload.settings).pressOn(action, this.cuis);
  }

  protected codeOf(settings: TSettings): KeyCode {
    return new SmalltalkCode(this.source(settings));
  }

  // The Smalltalk code the key sends to Cuis.
  protected abstract source(settings: TSettings): string;
}
