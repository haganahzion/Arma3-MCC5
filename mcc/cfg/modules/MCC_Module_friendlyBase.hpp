class MCC_Module_friendlyBase : Module_F
{
	scope = 2;
	isGlobal = 0;
	isTriggerActivated = 0;
	isDisposable = 0;
	category = "MCC";
	author = "haganahzion";
	displayName = "MCC 5 Friendly Base";
	icon = "\a3\ui_f\data\map\mapcontrol\hospital_ca.paa";
	picture = "\a3\ui_f\data\map\mapcontrol\hospital_ca.paa";
	vehicleClass = "Modules";
	function = "MCC_fnc_moduleFriendlyBase";
	functionPriority = 1;
	canSetArea = 1;
	canSetAreaShape = 0;
	canSetAreaHeight = 0;

	class AttributeValues
	{
		size3[] = {150,150,-1};
		isRectangle = 0;
	};

	class Attributes : AttributesBase
	{
		class baseSide : Combo
		{
			displayName = "Side";
			description = "Side whose medevac and air evac helicopters fly here.";
			typeName = "NUMBER";
			property = "MCC_ModuleFriendlyBase_side";
			class values
			{
				class West	{name = "BLUFOR"; value = 0; default = 1;};
				class East	{name = "OPFOR"; value = 1;};
				class Indep	{name = "Independent"; value = 2;};
			};
		};

		class baseRadius : Edit
		{
			displayName = "Radius (m)";
			description = "Landing zones are searched inside this radius. Left on 150, the area drawn around the module is used.";
			typeName = "NUMBER";
			defaultValue = "150";
			property = "MCC_ModuleFriendlyBase_radius";
		};

		class ModuleDescription : ModuleDescription{};
	};

	class ModuleDescription : ModuleDescription
	{
		description[] = {
			"Friendly base for medevac and air evac.",
			"Helicopters of the chosen side bring the wounded and evacuated squads to the nearest friendly base and land inside its area."
		};
	};
};
