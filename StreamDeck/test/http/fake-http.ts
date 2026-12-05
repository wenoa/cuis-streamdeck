import { Http } from "../../src/http/http";

export class FakeHttp implements Http {
  private lastSent = {};

  static answering(status: number) {
    return new FakeHttp(status);
  }

  constructor(private status = 200) {
  }

  async send(url: string, options: RequestInit) {
    this.lastSent = {
      url,
      options,
    };

    return new Response(null, { status: this.status });
  }

  lastRequest() {
    return this.lastSent;
  }
}
