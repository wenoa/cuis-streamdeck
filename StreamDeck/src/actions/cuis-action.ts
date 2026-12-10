import { KeyDownEvent, SingletonAction } from "@elgato/streamdeck";
import { CuisImages } from "../cuis/cuis-images";
import { KeyCode, SmalltalkCode } from "./key-code";
import { KeySettings } from "./key-settings";

export abstract class CuisAction<TSettings extends KeySettings = KeySettings> extends SingletonAction<TSettings> {
  constructor(protected images: CuisImages) {
    super();
  }

  override async onKeyDown({ action, payload }: KeyDownEvent<TSettings>) {
    await this.codeOf(payload.settings).pressOn(action, this.images.listeningOnThePortOf(payload.settings));
  }

  protected codeOf(settings: TSettings): KeyCode {
    return new SmalltalkCode(this.source(settings));
  }

  // The Smalltalk code the key sends to Cuis.
  protected abstract source(settings: TSettings): string;
}
