/*
	MCC_fnc_squadTerminalSideColor  (players)
	Map colour of a side on the terminal.
	Params:
		0: SIDE
	Returns: ARRAY - RGBA (a copy)
*/
#include "squadTerminalDefines.hpp"

params [["_side", sideUnknown, [sideUnknown]]];

switch (_side) do {
	case west: {+MCC_ST_COLOR_WEST};
	case east: {+MCC_ST_COLOR_EAST};
	case independent: {+MCC_ST_COLOR_INDEP};
	default {+MCC_ST_COLOR_OTHER};
}
