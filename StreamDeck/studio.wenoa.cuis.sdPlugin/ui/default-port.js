// The plugin tells the port that a key with an empty Port uses, which is shown greyed out in the field.
// It is set as an attribute: sdpi-components fails when the placeholder property is given a plain text,
// and that failure keeps the other messages of the plugin, like the items of the Object selector, from arriving.
SDPIComponents.streamDeckClient.sendToPropertyInspector.subscribe(({ payload }) => {
  if ("defaultPort" in payload) {
    document.querySelector("sdpi-textfield[setting='port']").setAttribute("placeholder", String(payload.defaultPort));
  }
});
