// MCC 5 Squad Terminal
// The dialog is empty: MCC_fnc_squadTerminalOnLoad creates every control at runtime with ctrlCreate,
// using the control classes below and the vanilla RscMapControl.
// The classes don't use vanilla base classes, so they work in the mod and in the mission version.
// idd must match MCC_ST_IDD in mcc\fnc\squadTerminal\squadTerminalDefines.hpp

class MCC_SquadTerminal_Text
{
	access = 0;
	idc = -1;
	type = 0;
	style = 0;
	x = 0;
	y = 0;
	w = 0.1;
	h = 0.04;
	text = "";
	font = "PuristaMedium";
	sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	colorBackground[] = {0, 0, 0, 0};
	colorText[] = {0.93, 0.94, 0.91, 1};
	colorShadow[] = {0, 0, 0, 0.5};
	shadow = 0;
	fixedWidth = 0;
	linespacing = 1;
	tooltipColorText[] = {1, 1, 1, 1};
	tooltipColorBox[] = {0.95, 0.62, 0.15, 1};
	tooltipColorShade[] = {0, 0, 0, 0.8};
};

class MCC_SquadTerminal_StructuredText
{
	access = 0;
	idc = -1;
	type = 13;
	style = 0;
	x = 0;
	y = 0;
	w = 0.1;
	h = 0.04;
	text = "";
	size = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	colorBackground[] = {0, 0, 0, 0};
	colorText[] = {0.93, 0.94, 0.91, 1};
	shadow = 0;
	class Attributes
	{
		font = "PuristaMedium";
		color = "#ECEFE8";
		colorLink = "#F29E26";
		align = "left";
		shadow = 0;
	};
};

class MCC_SquadTerminal_Button
{
	access = 0;
	idc = -1;
	type = 1;
	style = 2;
	x = 0;
	y = 0;
	w = 0.1;
	h = 0.04;
	text = "";
	font = "PuristaMedium";
	sizeEx = "(((((safezoneW / safezoneH) min 1.2) / 1.2) / 25) * 1)";
	colorText[] = {0.93, 0.94, 0.91, 1};
	colorDisabled[] = {0.5, 0.5, 0.5, 1};
	colorBackground[] = {0.16, 0.17, 0.17, 1};
	colorBackgroundDisabled[] = {0.1, 0.1, 0.1, 1};
	colorBackgroundActive[] = {0.95, 0.62, 0.15, 0.6};
	colorFocused[] = {0.22, 0.23, 0.23, 1};
	colorShadow[] = {0, 0, 0, 0};
	colorBorder[] = {0, 0, 0, 0};
	borderSize = 0;
	offsetX = 0;
	offsetY = 0;
	offsetPressedX = 0.001;
	offsetPressedY = 0.001;
	shadow = 0;
	soundEnter[] = {"\A3\ui_f\data\sound\RscButton\soundEnter", 0.09, 1};
	soundPush[] = {"\A3\ui_f\data\sound\RscButton\soundPush", 0.09, 1};
	soundClick[] = {"\A3\ui_f\data\sound\RscButton\soundClick", 0.09, 1};
	soundEscape[] = {"\A3\ui_f\data\sound\RscButton\soundEscape", 0.09, 1};
	tooltipColorText[] = {1, 1, 1, 1};
	tooltipColorBox[] = {0.95, 0.62, 0.15, 1};
	tooltipColorShade[] = {0, 0, 0, 0.8};
};

// Vietnam era screen style: green phosphor hover and focus instead of orange
class MCC_SquadTerminal_ButtonVintage: MCC_SquadTerminal_Button
{
	font = "EtelkaMonospacePro";
	colorText[] = {0.45, 0.95, 0.5, 1};
	colorDisabled[] = {0.2, 0.4, 0.25, 1};
	colorBackground[] = {0.05, 0.13, 0.07, 1};
	colorBackgroundDisabled[] = {0.03, 0.07, 0.04, 1};
	colorBackgroundActive[] = {0.45, 0.95, 0.5, 0.35};
	colorFocused[] = {0.08, 0.2, 0.1, 1};
	tooltipColorText[] = {0.45, 0.95, 0.5, 1};
	tooltipColorBox[] = {0.45, 0.95, 0.5, 1};
	tooltipColorShade[] = {0.02, 0.05, 0.03, 0.95};
};

class MCC_RscSquadTerminal
{
	idd = 9830;
	movingEnable = 0;
	enableSimulation = 1;
	onLoad = "_this call MCC_fnc_squadTerminalOnLoad";
	onUnload = "_this call MCC_fnc_squadTerminalOnUnload";
	class controlsBackground {};
	class controls {};
};
