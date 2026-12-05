import { describe, expect, it } from "vitest";
import { SendMessageAction } from "../../src/actions/send-message";
import { FakeCuis } from "../cuis/fake-cuis";
import { FakeKeyAction } from "../stream-deck/fake-key-action";

describe("SendMessageAction", () => {
  it("pressing each key asks Cuis to send the message of that key to its object", async () => {
    const cuis = new FakeCuis();
    const sendMessage = new SendMessageAction(cuis);
    await sendMessage.onKeyDown(new FakeKeyAction({
      object: "order",
      message: "confirm",
    }).pressed());

    await sendMessage.onKeyDown(new FakeKeyAction({
      object: "list",
      message: "add: 3",
    }).pressed());

    expect(cuis.lastEvaluation()).toBe("list add: 3");
  });

  it("pressing a key without an object shows an alert", async () => {
    const key = new FakeKeyAction({ message: "confirm" });
    const sendMessage = new SendMessageAction(new FakeCuis());

    await sendMessage.onKeyDown(key.pressed());

    expect(key.lastFeedback()).toBe("alert");
  });

  it("pressing a key whose object is only spaces shows an alert", async () => {
    const key = new FakeKeyAction({
      object: "   ",
      message: "confirm",
    });
    const sendMessage = new SendMessageAction(new FakeCuis());

    await sendMessage.onKeyDown(key.pressed());

    expect(key.lastFeedback()).toBe("alert");
  });

  it("pressing a key whose message is only spaces shows an alert", async () => {
    const key = new FakeKeyAction({
      object: "order",
      message: "   ",
    });
    const sendMessage = new SendMessageAction(new FakeCuis());

    await sendMessage.onKeyDown(key.pressed());

    expect(key.lastFeedback()).toBe("alert");
  });

  it("pressing a key without a message shows an alert", async () => {
    const key = new FakeKeyAction({ object: "order" });
    const sendMessage = new SendMessageAction(new FakeCuis());

    await sendMessage.onKeyDown(key.pressed());

    expect(key.lastFeedback()).toBe("alert");
  });
});
