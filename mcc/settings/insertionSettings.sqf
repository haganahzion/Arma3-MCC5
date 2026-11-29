//Air insertion: parachute, fast rope and helicopter landing of reinforcements and Zeus paradrops

//Parachute backpack given to units that jump without one
[
    "MCC_insertion_parachuteClass",
    "EDITBOX",
    ["Parachute backpack","Backpack class given to units that jump without a parachute. Their own backpack comes back after landing."],
    "MCC Insertion",
    "B_Parachute",
    true
] call CBA_fnc_addSetting;

//Jump height
[
    "MCC_insertion_jumpHeight",
    "SLIDER",
    ["Jump height (m)","Height above the ground of a normal parachute drop"],
    "MCC Insertion",
    [150, 1000, 300, 0],
    true
] call CBA_fnc_addSetting;

//No damage on the way down
[
    "MCC_insertion_safeDescent",
    "CHECKBOX",
    ["Safe descent","Parachute jumpers take no damage until they are on the ground (units on a fast rope are always protected)"],
    "MCC Insertion",
    true,
    true
] call CBA_fnc_addSetting;

//ACE fast rope
[
    "MCC_insertion_useACEFastRope",
    "CHECKBOX",
    ["Use ACE fast rope","With ACE loaded, helicopters that support it use ACE fast roping (a FRIES is fitted when needed)"],
    "MCC Insertion",
    true,
    true
] call CBA_fnc_addSetting;
