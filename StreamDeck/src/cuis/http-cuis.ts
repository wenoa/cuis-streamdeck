import { Binding } from "./binding";
import { Cuis } from "./cuis";
import { Icon, Picture } from "./drawing";
import { FailedEvaluation, SuccessfulEvaluation } from "./evaluation";
import { KeySettingsPanel } from "./key-settings-panel";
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

  async tellBindingsTo(panel: KeySettingsPanel): Promise<void> {
    const response = await this.post("bindings", "");

    await panel.showBindings(await response.json() as Binding[]);
  }

  private post(path: string, source: string) {
    return this.http.send(`http://127.0.0.1:${this.port}/${path}`, {
      method: "POST",
      body: source,
      headers: { Authorization: `Bearer ${this.token}` },
    });
  }
}
