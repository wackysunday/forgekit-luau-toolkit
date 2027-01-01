--!strict
-- Client UI helpers. Parent a HUD to PlayerGui and use these components.
local Widgets = {}

function Widgets.Label(parent: Instance, text: string, size: UDim2): TextLabel
	local label = Instance.new("TextLabel")
	label.Size = size
	label.BackgroundTransparency = 1
	label.TextColor3 = Color3.fromRGB(232, 237, 242)
	label.Font = Enum.Font.GothamMedium
	label.TextSize = 14
	label.TextXAlignment = Enum.TextXAlignment.Left
	label.Text = text
	label.Parent = parent
	return label
end

function Widgets.Round(gui: GuiObject, pixels: number)
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, pixels)
	corner.Parent = gui
end

function Widgets.Button(parent: Instance, text: string, accent: Color3): TextButton
	local button = Instance.new("TextButton")
	button.Size = UDim2.new(1, 0, 0, 36)
	button.Text = text
	button.Font = Enum.Font.GothamBold
	button.TextSize = 14
	button.TextColor3 = Color3.fromRGB(15, 25, 22)
	button.BackgroundColor3 = accent
	button.Parent = parent
	Widgets.Round(button, 8)
	return button
end

return Widgets
