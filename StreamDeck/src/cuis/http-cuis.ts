import { Cuis } from "./cuis";
import { Icon, Picture } from "./drawing";
import { FailedEvaluation, SuccessfulEvaluation } from "./evaluation";
import { Http } from "../http/http";

export class HttpCuis implements Cuis {
  constructor(private port: number, private token: string, private http: Http) {
  }

  async evaluate(source: string) {
    const response = await this.post("evaluations", source);

    return response.ok ? new SuccessfulEvaluation() : new FailedEvaluation();
  }

  async drawingOf(source: string) {
    const response = await this.post("displays", source);

    return response.status === 200 ? new Picture(await response.text()) : new Icon();
  }

  private post(path: string, source: string) {
    return this.http.send(`http://127.0.0.1:${this.port}/${path}`, {
      method: "POST",
      body: source,
      headers: { Authorization: `Bearer ${this.token}` },
    });
  }
}
