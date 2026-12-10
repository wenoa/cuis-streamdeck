import { describe, expect, it } from "vitest";
import { EvaluateAction } from "../../src/actions/evaluate";
import { HttpCuisImages } from "../../src/cuis/http-cuis-images";
import { FakeCuis } from "../cuis/fake-cuis";
import { FakeHttp } from "../http/fake-http";
import { FakeKeyAction } from "../stream-deck/fake-key-action";

describe("EvaluateAction", () => {
  it("pressing each key asks Cuis to evaluate the code of that key", async () => {
    const cuis = new FakeCuis();
    const evaluate = new EvaluateAction(cuis);
    await evaluate.onKeyDown(new FakeKeyAction({ source: "3 + 4" }).pressed());

    await evaluate.onKeyDown(new FakeKeyAction({ source: "Smalltalk version" }).pressed());

    expect(cuis.lastEvaluation()).toBe("Smalltalk version");
  });

  describe("when a key without code is pressed", () => {
    it("shows an alert without asking Cuis anything", async () => {
      const key = new FakeKeyAction({});
      const http = new FakeHttp();
      const evaluate = new EvaluateAction(new HttpCuisImages(2847, "secret", http));

      await evaluate.onKeyDown(key.pressed());

      expect(key.lastFeedback()).toBe("alert");
      expect(http.sentRequests()).toEqual([]);
    });
  });

  describe("when a key whose code was erased is pressed", () => {
    it("shows an alert without asking Cuis anything", async () => {
      const key = new FakeKeyAction({ source: "" });
      const http = new FakeHttp();
      const evaluate = new EvaluateAction(new HttpCuisImages(2847, "secret", http));

      await evaluate.onKeyDown(key.pressed());

      expect(key.lastFeedback()).toBe("alert");
      expect(http.sentRequests()).toEqual([]);
    });
  });

  describe("when a key whose code is only spaces is pressed", () => {
    it("shows an alert without asking Cuis anything", async () => {
      const key = new FakeKeyAction({ source: "   " });
      const http = new FakeHttp();
      const evaluate = new EvaluateAction(new HttpCuisImages(2847, "secret", http));

      await evaluate.onKeyDown(key.pressed());

      expect(key.lastFeedback()).toBe("alert");
      expect(http.sentRequests()).toEqual([]);
    });
  });
});
