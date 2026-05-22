const { Widget } = ags;
const { Box, Button, Label, EventBox } = Widget;

const activeWorkspace = 1;
const occupiedWorkspaces = [1, 2, 3];

export default (index) => {
  const isActive = index === activeWorkspace;
  const isOccupied = occupiedWorkspaces.includes(index);

  let className = 'workspace-pill';
  if (isActive) className += ' workspace-pill-active';
  else if (isOccupied) className += ' workspace-pill-occupied';

  return EventBox({
    className,
    onClicked: () => Utils.exec(`hyprctl dispatch workspace ${index}`),
    child: Label({ label: `${index}` }),
  });
};
