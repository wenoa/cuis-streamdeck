// The plugin tells the port that a key with an empty Port uses, which is shown greyed out in the field.
SDPIComponents.streamDeckClient.sendToPropertyInspector.subscribe(({ payload }) => {
  document.querySelector("sdpi-textfield[setting='port']").placeholder = String(payload.defaultPort);
});
