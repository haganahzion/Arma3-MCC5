// Kept for missions made before the per-side base modules; hidden from the editor list
class MCC_Module_friendlyBase : Module_F
{
	scope = 1;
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

// One base module per side. The side is fixed by the module (MCC_baseSide: 0 BLUFOR, 1 OPFOR, 2 Independent),
// so there is nothing to pick; only the radius can be set.
class MCC_Module_baseBLUFOR : MCC_Module_friendlyBase
{
	scope = 2;
	displayName = "MCC 5 BLUFOR Base";
	icon = "\A3\ui_f\data\map\markers\nato\b_hq.paa";
	picture = "\A3\ui_f\data\map\markers\nato\b_hq.paa";
	MCC_baseSide = 0;

	class Attributes : AttributesBase
	{
		class baseRadius : Edit
		{
			displayName = "Radius (m)";
			description = "Landing zones and the supply truck spawn are searched inside this radius. Left on 150, the area drawn around the module is used.";
			typeName = "NUMBER";
			defaultValue = "150";
			property = "MCC_ModuleBaseBLUFOR_radius";
		};
		class ModuleDescription : ModuleDescription{};
	};

	class ModuleDescription : ModuleDescription
	{
		description[] = {
			"BLUFOR base.",
			"BLUFOR medevac and air evac helicopters bring the wounded and evacuated squads here, and BLUFOR supply trucks start from here."
		};
	};
};

class MCC_Module_baseOPFOR : MCC_Module_baseBLUFOR
{
	displayName = "MCC 5 OPFOR Base";
	icon = "\A3\ui_f\data\map\markers\nato\o_hq.paa";
	picture = "\A3\ui_f\data\map\markers\nato\o_hq.paa";
	MCC_baseSide = 1;

	class Attributes : Attributes
	{
		class baseRadius : baseRadius
		{
			property = "MCC_ModuleBaseOPFOR_radius";
		};
		class ModuleDescription : ModuleDescription{};
	};

	class ModuleDescription : ModuleDescription
	{
		description[] = {
			"OPFOR base.",
			"OPFOR medevac and air evac helicopters bring the wounded and evacuated squads here, and OPFOR supply trucks start from here."
		};
	};
};

class MCC_Module_baseIndep : MCC_Module_baseBLUFOR
{
	displayName = "MCC 5 Independent Base";
	icon = "\A3\ui_f\data\map\markers\nato\n_hq.paa";
	picture = "\A3\ui_f\data\map\markers\nato\n_hq.paa";
	MCC_baseSide = 2;

	class Attributes : Attributes
	{
		class baseRadius : baseRadius
		{
			property = "MCC_ModuleBaseIndep_radius";
		};
		class ModuleDescription : ModuleDescription{};
	};

	class ModuleDescription : ModuleDescription
	{
		description[] = {
			"Independent base.",
			"Independent medevac and air evac helicopters bring the wounded and evacuated squads here, and Independent supply trucks start from here."
		};
	};
};
