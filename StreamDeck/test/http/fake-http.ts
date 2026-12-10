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

  constructor(private status = 200, private picture: string | null = null) {
  }

  async send(url: string, options: RequestInit) {
    this.sent.push({
      url,
      options,
    });

    return new Response(url.endsWith("/displays") ? this.picture : null, { status: this.status });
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
