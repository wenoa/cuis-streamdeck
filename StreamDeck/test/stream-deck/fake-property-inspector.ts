import { JsonValue } from "@elgato/utils";

export class FakePropertyInspector {
  private lastSent: JsonValue = null;

  async sendToPropertyInspector(payload: JsonValue) {
    this.lastSent = payload;
  }

  lastMessage() {
    return this.lastSent;
  }
}
