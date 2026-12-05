import { action, KeyDownEvent, SingletonAction } from "@elgato/streamdeck";
import { Cuis } from "../cuis/cuis";

type SendMessageSettings = {
  object?: string;
  message?: string;
};

@action({ UUID: "studio.wenoa.cuis.send-message" })
export class SendMessageAction extends SingletonAction<SendMessageSettings> {
  constructor(private cuis: Cuis) {
    super();
  }

  override async onKeyDown({ action, payload }: KeyDownEvent<SendMessageSettings>) {
    const { object = "", message = "" } = payload.settings;

    if (object.trim() === "" || message.trim() === "") {
      await action.showAlert();
    } else {
      const evaluation = await this.cuis.evaluate(`${object} ${message}`);

      await evaluation.showOn(action);
    }
  }
}
