const { Plugin } = require("obsidian");
const { ViewPlugin } = require("@codemirror/view");

const SUB_HR = /^\s{0,3}-{5,}\s*$/;

// Live preview replaces hr lines with a block widget (div.hr.cm-line > hr),
// so tag those widgets after each DOM update based on their source line.
function tagWidgets(view) {
  for (const el of view.contentDOM.querySelectorAll(":scope > .hr")) {
    let sub = false;
    try {
      const line = view.state.doc.lineAt(view.posAtDOM(el));
      sub = SUB_HR.test(line.text);
    } catch (e) {}
    el.classList.toggle("sub-hr", sub);
  }
}

const livePreview = ViewPlugin.fromClass(
  class {
    constructor(view) {
      this.view = view;
      this.schedule();
    }
    update() {
      this.schedule();
    }
    schedule() {
      this.view.requestMeasure({ read: () => null, write: () => tagWidgets(this.view) });
    }
  }
);

module.exports = class SubDivider extends Plugin {
  onload() {
    this.registerEditorExtension(livePreview);
    this.registerMarkdownPostProcessor((el, ctx) => {
      const hrs = el.querySelectorAll("hr");
      if (!hrs.length) return;
      const info = ctx.getSectionInfo(el);
      if (!info) return;
      const src = info.text.split("\n").slice(info.lineStart, info.lineEnd + 1);
      if (src.some((l) => SUB_HR.test(l))) hrs.forEach((hr) => hr.classList.add("sub"));
    });
  }
};
