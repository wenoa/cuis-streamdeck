import { describe, expect, it } from "vitest";
import { SendMessageAction } from "../../src/actions/send-message";
import { HttpCuisImages } from "../../src/cuis/http-cuis-images";
import { FakeCuis } from "../cuis/fake-cuis";
import { FakeHttp } from "../http/fake-http";
import { FakeKeyAction } from "../stream-deck/fake-key-action";

const clockPicture = "data:image/png;base64,iVBORw0KGgo=";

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

  describe("when its key appears", () => {
    it("shows the drawing Cuis answers", async () => {
      const key = new FakeKeyAction({
        object: "clock",
        message: "turnRed",
      });
      const sendMessage = new SendMessageAction(FakeCuis.drawing(clockPicture));

      await sendMessage.onWillAppear(key.appeared());

      expect(key.lastImage()).toBe(clockPicture);
    });

    describe("and the key has no message yet", () => {
      it("shows the drawing Cuis answers for its object", async () => {
        const key = new FakeKeyAction({
          object: "clock",
          message: "",
        });
        const http = FakeHttp.drawing(clockPicture);
        const sendMessage = new SendMessageAction(new HttpCuisImages(2847, "secret", http));

        await sendMessage.onWillAppear(key.appeared());

        expect(http.sentRequests()).toEqual([
          {
            url: "http://127.0.0.1:2847/displays",
            body: "clock",
          },
        ]);
        expect(key.lastImage()).toBe(clockPicture);
      });
    });

    describe("and the key has no object", () => {
      it("shows the icon of the action without an alert and without asking Cuis anything", async () => {
        const key = new FakeKeyAction({
          object: "",
          message: "turnRed",
        });
        const http = FakeHttp.drawing(clockPicture);
        const sendMessage = new SendMessageAction(new HttpCuisImages(2847, "secret", http));

        await sendMessage.onWillAppear(key.appeared());

        expect(key.lastImage()).toBe("icon");
        expect(key.lastFeedback()).toBe("");
        expect(http.sentRequests()).toEqual([]);
      });
    });
  });

  describe("when the object of its key is chosen in the settings panel", () => {
    it("shows the drawing Cuis answers for that object", async () => {
      const key = new FakeKeyAction({
        object: "",
        message: "",
      });
      const http = FakeHttp.drawing(clockPicture);
      const sendMessage = new SendMessageAction(new HttpCuisImages(2847, "secret", http));

      await sendMessage.onDidReceiveSettings(key.changedTo({
        object: "clock",
        message: "",
      }));

      expect(http.sentRequests()).toEqual([
        {
          url: "http://127.0.0.1:2847/displays",
          body: "clock",
        },
      ]);
      expect(key.lastImage()).toBe(clockPicture);
    });
  });

  describe("when its key is pressed", () => {
    it("shows the drawing Cuis answers", async () => {
      const key = new FakeKeyAction({
        object: "clock",
        message: "turnRed",
      });
      const sendMessage = new SendMessageAction(FakeCuis.drawing(clockPicture));

      await sendMessage.onKeyDown(key.pressed());

      expect(key.lastImage()).toBe(clockPicture);
    });

    describe.each([
      ["has no object", { message: "confirm" }],
      ["has only spaces as its object", {
        object: "   ",
        message: "confirm",
      }],
      ["has no message", { object: "order" }],
      ["has only spaces as its message", {
        object: "order",
        message: "   ",
      }],
    ])("and the key %s", (_, settings) => {
      it("shows an alert without asking Cuis anything", async () => {
        const key = new FakeKeyAction(settings);
        const http = new FakeHttp();
        const sendMessage = new SendMessageAction(new HttpCuisImages(2847, "secret", http));

        await sendMessage.onKeyDown(key.pressed());

        expect(key.lastFeedback()).toBe("alert");
        expect(http.sentRequests()).toEqual([]);
      });
    });

    describe("and the message of the key fails", () => {
      it("shows an alert without asking Cuis for the drawing of the object", async () => {
        const key = new FakeKeyAction({
          object: "clock",
          message: "explode",
        });
        const http = FakeHttp.answering(500);
        const sendMessage = new SendMessageAction(new HttpCuisImages(2847, "secret", http));

        await sendMessage.onKeyDown(key.pressed());

        expect(key.lastFeedback()).toBe("alert");
        expect(http.sentRequests()).toEqual([
          {
            url: "http://127.0.0.1:2847/evaluations",
            body: "clock explode",
          },
        ]);
      });
    });
  });
});
