import { Binding } from "../../src/cuis/binding";
import { Http } from "../../src/http/http";

export class FakeHttp implements Http {
  private sent: { url: string; options: RequestInit }[] = [];

  static answering(status: number) {
    return new FakeHttp(status);
  }

  // Cuis answers the drawing of a key with this picture.
  static drawing(picture: string) {
    return new FakeHttp(200, picture);
  }

  // Cuis answers the list of the bindings of Stream Deck with these ones.
  static listing(bindings: Binding[]) {
    return new FakeHttp(200, JSON.stringify(bindings));
  }

  constructor(private status = 200, private body: string | null = null) {
  }

  async send(url: string, options: RequestInit) {
    this.sent.push({
      url,
      options,
    });

    return new Response(this.body, { status: this.status });
  }

  lastRequest() {
    return this.sent.at(-1);
  }

  sentRequests() {
    return this.sent.map(({ url, options }) => ({
      url,
      body: options.body,
    }));
  }

  reachedPorts() {
    return [...new Set(this.sent.map(({ url }) => new URL(url).port))];
  }
}
