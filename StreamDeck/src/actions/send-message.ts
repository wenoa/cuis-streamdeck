import { action } from "@elgato/streamdeck";
import { CuisAction } from "./cuis-action";
import { IncompleteCode } from "./key-code";
import { KeySettings } from "./key-settings";

type SendMessageSettings = KeySettings & {
  object?: string;
  message?: string;
};

@action({ UUID: "studio.wenoa.cuis.send-message" })
export class SendMessageAction extends CuisAction<SendMessageSettings> {
  protected source({ object, message }: SendMessageSettings) {
    return `${object} ${message}`;
  }

  protected override codeOf(settings: SendMessageSettings) {
    const { object = "", message = "" } = settings;

    if (object.trim() === "" || message.trim() === "") {
      return new IncompleteCode();
    }

    return super.codeOf(settings);
  }
}
