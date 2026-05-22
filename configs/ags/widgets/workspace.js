const { Widget, Utils, Variable } = ags;
const { Box, Button, Label, EventBox } = Widget;

const activeWorkspace = Variable(1, {
  poll: [500, () => {
    try {
      const data = Utils.exec('hyprctl activeworkspace -j 2>/dev/null || echo "{}"');
      return JSON.parse(data).id || 1;
    } catch { return 1; }
  }],
});

const occupiedWorkspaces = Variable([], {
  poll: [500, () => {
    try {
      const data = Utils.exec('hyprctl workspaces -j 2>/dev/null || echo "[]"');
      return JSON.parse(data).map(w => w.id).filter(id => id > 0).sort((a, b) => a - b);
    } catch { return []; }
  }],
});

export default (index) => {
  const className = Utils.merge(
    [activeWorkspace.bind(), occupiedWorkspaces.bind()],
    (aw, ows) => {
      let cls = 'workspace-pill';
      if (aw === index) cls += ' workspace-pill-active';
      else if (ows.includes(index)) cls += ' workspace-pill-occupied';
      return cls;
    },
  );

  return EventBox({
    className,
    onClicked: () => Utils.exec(`hyprctl dispatch workspace ${index}`),
    child: Label({ label: `${index}` }),
  });
};
