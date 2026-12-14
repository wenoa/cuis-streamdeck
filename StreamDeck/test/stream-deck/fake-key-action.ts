import { DidReceiveSettingsEvent, KeyDownEvent, WillAppearEvent } from "@elgato/streamdeck";

type KeySettings = KeyDownEvent["payload"]["settings"];

export class FakeKeyAction<TSettings extends KeySettings> implements Partial<KeyDownEvent<TSettings>["action"]> {
  private lastShownFeedback = "";
  private lastShownImage = "";

  constructor(private settings = {} as TSettings) {
  }

  async showAlert() {
    await new Promise(resolve => setTimeout(resolve));
    this.lastShownFeedback = "alert";
  }

  // Without an image, the key goes back to the icon of its action.
  async setImage(image?: string) {
    await new Promise(resolve => setTimeout(resolve));
    this.lastShownImage = image ?? "icon";
  }

  lastFeedback() {
    return this.lastShownFeedback;
  }

  lastImage() {
    return this.lastShownImage;
  }

  pressed() {
    return {
      action: this,
      payload: { settings: this.settings },
    } as unknown as KeyDownEvent<TSettings>;
  }

  appeared() {
    return {
      action: this,
      payload: { settings: this.settings },
    } as unknown as WillAppearEvent<TSettings>;
  }

  // The settings panel of the key changed its settings to these ones.
  changedTo(settings: TSettings) {
    this.settings = settings;

    return {
      action: this,
      payload: { settings: this.settings },
    } as unknown as DidReceiveSettingsEvent<TSettings>;
  }
}
