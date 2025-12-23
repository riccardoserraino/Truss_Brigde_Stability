% Extract data from 2 subplots into separate vectors
figFile = 'file_name.fig';

% Open the .fig file
fig = openfig(figFile, 'invisible');

% Get all axes
axesHandles = findall(fig, 'type', 'axes');

% Extract data from first subplot
line1 = findall(axesHandles(1), 'Type', 'line');
x1 = get(line1(1), 'XData');
y1 = get(line1(1), 'YData');

% Extract data from second subplot
line2 = findall(axesHandles(2), 'Type', 'line');
x2 = get(line2(1), 'XData');
y2 = get(line2(1), 'YData');

% Close the figure
close(fig);

