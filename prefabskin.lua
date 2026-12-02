require("class")
require("prefabs")


--tuck_torso = "full" - torso goes behind pelvis slot
--tuck_torso = "none" - torso goes above the skirt
--tuck_torso = "skirt" - torso goes betwen the skirt and pelvis (the default)
BASE_TORSO_TUCK = {}

BASE_ALTERNATE_FOR_BODY = {}
BASE_ALTERNATE_FOR_SKIRT = {}
ONE_PIECE_SKIRT = {}

BASE_LEGS_SIZE = {}
BASE_FEET_SIZE = {}

SKIN_FX_PREFAB = {}
SKIN_SOUND_FX = {}

local function AddSkinSounds(inst)
    -- NOTES(JBK): Do not do fancy shorthand loops these should be easily searchable.
    -- FIXME(JBK): These variable names for them being stored on the inst are not consistent.
    local sounds = SKIN_SOUND_FX[inst:GetSkinName()]
    if sounds then
        -- Weapon
        inst.hit_skin_sound = sounds.hit
        -- Whip
        inst.skin_sound_small = sounds.small
        inst.skin_sound_large = sounds.large
        -- Equipment
        inst.skin_equip_sound = sounds.equip
        -- Chest
        inst.skin_place_sound = sounds.place
        inst.skin_open_sound = sounds.open
        inst.skin_close_sound = sounds.close
        -- Bundle Wrap
        inst.skin_wrap_sound = sounds.wrap
        -- Bug Net
        inst.overridebugnetsound = sounds.net
        -- Glomling [string], reviver [string], staff [string], WX-78 scanner [table]
        inst.skin_sound = sounds.genericuse -- FIXME(JBK): This variable name on both sides and split the objects out.
        -- Staff
        inst.skin_castsound = sounds.cast
        -- Orange Staff
        if inst.components.blinkstaff and (sounds.preteleport or sounds.postteleport) then
            inst.components.blinkstaff:SetSoundFX(sounds.preteleport, sounds.postteleport)
        end
        -- Generic flag for nosounds depending on the prefab context.
        inst.skin_nosound = sounds.nosound
    end
end
local function RemoveSkinSounds(inst)
    -- Weapon
    inst.hit_skin_sound = nil
    -- Whip
    inst.skin_sound_small = nil
    inst.skin_sound_large = nil
    -- Equipment
    inst.skin_equip_sound = nil
    -- Chest
    inst.skin_place_sound = nil
    inst.skin_open_sound = nil
    inst.skin_close_sound = nil
    -- Bundle Wrap
    inst.skin_wrap_sound = nil
    -- Bug Net
    inst.overridebugnetsound = nil
    -- Glomling, reviver, staff
    inst.skin_sound = nil
    -- Staff
    inst.skin_castsound = nil
    -- Orange Staff
    if inst.components.blinkstaff then
        inst.components.blinkstaff:ResetSoundFX()
    end
    -- Generic flag for nosounds depending on the prefab context.
    inst.skin_nosound = nil
end

local function LanternPostCommonInit(inst)
    if inst.neighbour_lights then
		for light in pairs(inst.neighbour_lights) do
            if not TheNet:IsDedicated() then
			    light:OnSkinDirty()
            end
            light.update_skin:push()
		end
	end
end

local function LanternPostClearInit(inst)
    if inst.neighbour_lights then
		for light in pairs(inst.neighbour_lights) do
            if not TheNet:IsDedicated() then
			    light:OnSkinDirty()
            end
            light.update_skin:push()
		end
	end
end

--------------------------------------------------------------------------
--[[ Basic skin functions ]]
--------------------------------------------------------------------------
--Note(Peter): If you use basic_init_fn/basic_clear_fn and won't have a default bank, then you'll need to set swap data in MakeInventoryFloatable
function basic_init_fn( inst, build_name, def_build, filter_fn )
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, def_build)
    if inst.components.inventoryitem ~= nil then
        local skin_name = inst:GetSkinName()
        if filter_fn then
            skin_name = filter_fn(skin_name)
        end
        if inst.components.container ~= nil and inst.components.container:IsOpen() then
            skin_name = skin_name .. "_open"
        end
        inst.components.inventoryitem:ChangeImageName(skin_name)
    end

    if inst.components.floater ~= nil then
        if inst.components.floater:IsFloating() then
            inst.components.floater:SwitchToDefaultAnim(true)
            inst.components.floater:SwitchToFloatAnim()
        end
    end
end
function basic_clear_fn(inst, def_build)
    inst.AnimState:SetBuild(def_build)
    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem:ChangeImageName()
    end

    if inst.components.floater ~= nil then
        if inst.components.floater:IsFloating() then
            inst.components.floater:SwitchToDefaultAnim(true)
            inst.components.floater:SwitchToFloatAnim()
        end
    end
end

backpack_init_fn = function(inst, build_name, fns)
    basic_init_fn(inst, build_name, "swap_backpack")

	if not TheWorld.ismastersim then
		return
	end

	if inst.backpack_skin_fns and inst.backpack_skin_fns.uninitialize then
		inst.backpack_skin_fns.uninitialize(inst)
	end
	inst.backpack_skin_fns = fns
	if fns and fns.initialize then
		fns.initialize(inst)
	end
    if inst.OnBackpackSkinChanged then
        inst:OnBackpackSkinChanged(build_name)
    end
end
backpack_clear_fn = function(inst)
    basic_clear_fn(inst, "swap_backpack")
	if inst.backpack_skin_fns then
		if inst.backpack_skin_fns.uninitialize then
			inst.backpack_skin_fns.uninitialize(inst)
		end
		inst.backpack_skin_fns = nil
	end
    if inst.OnBackpackSkinChanged then
        inst:OnBackpackSkinChanged(nil)
    end
end

spicepack_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "swap_chefpack" ) end
spicepack_clear_fn = function(inst) basic_clear_fn(inst, "swap_chefpack" ) end

krampus_sack_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "swap_krampus_sack" ) end
krampus_sack_clear_fn = function(inst) basic_clear_fn(inst, "swap_krampus_sack" ) end

piggyback_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "swap_piggyback" ) end
piggyback_clear_fn = function(inst) basic_clear_fn(inst, "swap_piggyback" ) end

icepack_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "swap_icepack") end
icepack_clear_fn = function(inst) basic_clear_fn(inst, "swap_icepack") end

ruins_bat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "swap_ruins_bat" ) end
ruins_bat_clear_fn = function(inst) basic_clear_fn(inst, "swap_ruins_bat" ) end

hambat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "ham_bat" ) end
hambat_clear_fn = function(inst) basic_clear_fn(inst, "ham_bat" ) end

batbat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "batbat" ) end
batbat_clear_fn = function(inst) basic_clear_fn(inst, "batbat" ) end

boomerang_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "boomerang" ) end
boomerang_clear_fn = function(inst) basic_clear_fn(inst, "boomerang" ) end

mighty_gym_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "mighty_gym")
    local mightygym = inst.components.mightygym
    if mightygym then
        mightygym:SetLevelArt(mightygym:CalcWeight(), mightygym.strongman)
    end
end
mighty_gym_clear_fn = function(inst)
    basic_clear_fn(inst, "mighty_gym")
    local mightygym = inst.components.mightygym
    if mightygym then
        mightygym:SetLevelArt(mightygym:CalcWeight(), mightygym.strongman)
    end
end
armor_bramble_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "armor_bramble") end
armor_bramble_clear_fn = function(inst) basic_clear_fn(inst, "armor_bramble") end

local function _set_round_furniture_facings(inst, facings)
	if facings == 8 then
		inst.Transform:SetEightFaced()
	elseif facings == 4 then
		inst.Transform:SetFourFaced()
	else
		inst.Transform:SetNoFaced()
	end
end

wood_table_round_init_fn = function(inst, build_name, facings)
	basic_init_fn(inst, build_name, "wood_table_round")
	_set_round_furniture_facings(inst, facings)
end
wood_table_round_clear_fn = function(inst)
	basic_clear_fn(inst, "wood_table_round")
	inst.Transform:SetNoFaced()
end
wood_table_square_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "wood_table_square") end
wood_table_square_clear_fn = function(inst) basic_clear_fn(inst, "wood_table_square") end
wood_stool_init_fn = function(inst, build_name, facings)
	basic_init_fn(inst, build_name, "wood_stool")
	_set_round_furniture_facings(inst, facings)
end
wood_stool_clear_fn = function(inst)
	basic_clear_fn(inst, "wood_stool")
	inst.Transform:SetNoFaced()
end
wood_chair_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "wood_chair_chair")
    if not TheWorld.ismastersim then
        return
    end
    if inst.back then
        inst.back.AnimState:OverrideItemSkinSymbol("chair01_parts", build_name, "chair01_parts", inst.GUID, "wood_chair_chair")
    end
end
wood_chair_clear_fn = function(inst)
    basic_clear_fn(inst, "wood_chair_chair")
    if not TheWorld.ismastersim then
        return
    end
    if inst.back then
        inst.back.AnimState:ClearOverrideSymbol("chair01_parts")
    end
end
stone_table_round_init_fn = function(inst, build_name, facings)
	basic_init_fn(inst, build_name, "stone_table_round")
	_set_round_furniture_facings(inst, facings)
end
stone_table_round_clear_fn = function(inst)
	basic_clear_fn(inst, "stone_table_round")
	inst.Transform:SetNoFaced()
end
stone_table_square_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "stone_table_square") end
stone_table_square_clear_fn = function(inst) basic_clear_fn(inst, "stone_table_square") end
stone_stool_init_fn = function(inst, build_name, facings)
	basic_init_fn(inst, build_name, "stone_chair_stool")
	_set_round_furniture_facings(inst, facings)
end
stone_stool_clear_fn = function(inst)
	basic_clear_fn(inst, "stone_chair_stool")
	inst.Transform:SetFourFaced() --yes! base is 4-faced
end
stone_chair_init_fn = function(inst, build_name)
	basic_init_fn(inst, build_name, "stone_chair")
    if not TheWorld.ismastersim then
        return
    end
    if inst.back then
		inst.back.AnimState:OverrideItemSkinSymbol("chair01_parts", build_name, "chair01_parts", inst.GUID, "stone_chair")
    end
end
stone_chair_clear_fn = function(inst)
	basic_clear_fn(inst, "stone_chair")
    if not TheWorld.ismastersim then
        return
    end
    if inst.back then
        inst.back.AnimState:ClearOverrideSymbol("chair01_parts")
    end
end
decor_centerpiece_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "decor_centerpiece") end
decor_centerpiece_clear_fn = function(inst) basic_clear_fn(inst, "decor_centerpiece") end
decor_flowervase_init_fn = function(inst, build_name)
	basic_init_fn(inst, build_name, "decor_flowervase")
	if not TheWorld.ismastersim then
		return
	end
	inst:RefreshImage()
end
decor_flowervase_clear_fn = function(inst)
	basic_clear_fn(inst, "decor_flowervase")
	if not TheWorld.ismastersim then
		return
	end
	inst:RefreshImage()
end
decor_lamp_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "decor_lamp") end
decor_lamp_clear_fn = function(inst) basic_clear_fn(inst, "decor_lamp") end
phonograph_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "decor_phonograph") end
phonograph_clear_fn = function(inst) basic_clear_fn(inst, "decor_phonograph") end
decor_pictureframe_init_fn = function(inst, build_name)
	basic_init_fn(inst, build_name, "decor_pictureframe")
	if not TheWorld.ismastersim then
		return
	end
	inst:RefreshImage()
end
decor_pictureframe_clear_fn = function(inst)
	basic_clear_fn(inst, "decor_pictureframe")
	if not TheWorld.ismastersim then
		return
	end
	inst:RefreshImage()
end
decor_portraitframe_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "decor_portraitframe") end
decor_portraitframe_clear_fn = function(inst) basic_clear_fn(inst, "decor_portraitframe") end
magician_chest_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "magician_chest") end
magician_chest_clear_fn = function(inst) basic_clear_fn(inst, "magician_chest") end

function critter_lunarmothling_clear_fn(inst)
    inst.AnimState:SetBuild("lunarmoth_build")
end
function critter_lunarmothling_builder_clear_fn(inst)
    inst.linked_skinname = nil
end
function staff_tornado_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "tornado_stick")
    inst.linked_skinname = build_name:gsub("stick_", "") -- tornado_stick_skinname -> tornado_skinname
end
function staff_tornado_clear_fn(inst)
    basic_clear_fn(inst, "tornado_stick")
    inst.linked_skinname = nil
end
function tornado_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "tornado")
end
function tornado_clear_fn(inst)
    basic_clear_fn(inst, "tornado")
end
function succulent_potted_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "succulent_potted")
    inst.AnimState:ClearOverrideSymbol("succulent")
end
function succulent_potted_clear_fn(inst)
    basic_clear_fn(inst, "succulent_potted")
    inst:SetupPlant()
end
function raincoat_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "torso_rain")
end
function raincoat_clear_fn(inst)
    basic_clear_fn(inst, "torso_rain")
end
local function FixBeefBellInvIcon(inst, build_name)
    if inst.components.inventoryitem ~= nil then
        if inst:HasTag("nobundling") then
            build_name = (build_name or inst.prefab) .. "_linked"
        end
        inst.components.inventoryitem:ChangeImageName(build_name)
    end
end
function beef_bell_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "cowbell")
    FixBeefBellInvIcon(inst, build_name)
end
function beef_bell_clear_fn(inst)
    basic_clear_fn(inst, "cowbell")
    FixBeefBellInvIcon(inst, nil)
end
function deserthat_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "hat_desert")
end
function deserthat_clear_fn(inst)
    basic_clear_fn(inst, "hat_desert")
end
function goggleshat_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "hat_goggles")
end
function goggleshat_clear_fn(inst)
    basic_clear_fn(inst, "hat_goggles")
end
function eyeturret_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "eyeball_turret")
    if inst.components.placer then
        inst.AnimState:ClearOverrideSymbol("horn")
    end
    inst.AnimState:OverrideSymbol("click", "eyeball_turret", "click")
    inst.AnimState:OverrideSymbol("glow", "eyeball_turret", "glow")
    inst.AnimState:OverrideSymbol("redeye", "eyeball_turret", "redeye")
    for i = 1, 6 do
        local symbol = "Symbol " .. tostring(i) -- Old art file.
        inst.AnimState:OverrideSymbol(symbol, "eyeball_turret", symbol)
    end
    if inst.base then
        inst.base:FixupSkins()
    end
end
function eyeturret_clear_fn(inst)
    basic_clear_fn(inst, "eyeball_turret")
    inst.AnimState:ClearOverrideSymbol("click")
    inst.AnimState:ClearOverrideSymbol("glow")
    inst.AnimState:ClearOverrideSymbol("redeye")
    for i = 1, 6 do
        local symbol = "Symbol " .. tostring(i) -- Old art file.
        inst.AnimState:ClearOverrideSymbol(symbol)
    end
    if inst.base then
        inst.base:FixupSkins()
    end
end
function eyeturret_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name
    basic_init_fn(inst, build_name, "eyeball_turret_object")
end
function eyeturret_item_clear_fn(inst)
    inst.linked_skinname = nil
    basic_clear_fn(inst, "eyeball_turret_object")
end
function moondial_init_fn(inst, build_name)
    inst.AnimState:OverrideItemSkinSymbol("basin", build_name, "basin", inst.GUID, "moondial_build")
end
function moondial_clear_fn(inst)
    inst.AnimState:ClearOverrideSymbol("basin")
end
function sewing_mannequin_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "sewing_mannequin")
end
function sewing_mannequin_clear_fn(inst)
    basic_clear_fn(inst, "sewing_mannequin")
end

local winona_battery_high_skin_symbols = {
    "wire_tip", "wire_red", "wire_blue",
    "plug_off", "plug",
    "panel",
    "burnt",
    "body",
    "rack_frame_back", "rack_frame", "rack_base",
}
function winona_battery_high_init_fn(inst, build_name)
    if inst.prefab == "winona_battery_high_item" then
        winona_battery_high_item_init_fn(inst, build_name)
        return
    end

    if inst.prefab == "winona_battery_high_item_placer" and inst.components.placer then
        for _, v in pairs(inst.components.placer.linked) do
            for _, symbol in ipairs(winona_battery_high_skin_symbols) do
                v.AnimState:OverrideItemSkinSymbol(symbol, build_name, symbol, inst.GUID, "winonabattery_high")
            end
        end
    end
    for _, symbol in ipairs(winona_battery_high_skin_symbols) do
        inst.AnimState:OverrideItemSkinSymbol(symbol, build_name, symbol, inst.GUID, "winonabattery_high")
    end
end
function winona_battery_high_clear_fn(inst)
    if inst.prefab == "winona_battery_high_item" then
        winona_battery_high_item_clear_fn(inst)
        return
    end

    for _, symbol in ipairs(winona_battery_high_skin_symbols) do
        inst.AnimState:ClearOverrideSymbol(symbol)
    end
end
local function winona_battery_high_item_filter(skin_name)
    if not skin_name:find("_item") then
        skin_name = skin_name:gsub("winonabattery_high", "winonabattery_high_item")
    end
    return skin_name
end
function winona_battery_high_item_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "winona_battery_high_item", winona_battery_high_item_filter)
end
function winona_battery_high_item_clear_fn(inst)
    basic_clear_fn(inst, "winona_battery_high")
end

local winona_battery_low_skin_symbols = {
    "wire_tip", "wire_red", "wire_blue",
    "plug_off", "plug",
    "panel",
    "burnt",
    "body", "body_2",
}
function winona_battery_low_init_fn(inst, build_name)
    if inst.prefab == "winona_battery_low_item" then
        winona_battery_low_item_init_fn(inst, build_name)
        return
    end

    if inst.prefab == "winona_battery_low_item_placer" and inst.components.placer then
        for _, v in pairs(inst.components.placer.linked) do
            for _, symbol in ipairs(winona_battery_low_skin_symbols) do
                v.AnimState:OverrideItemSkinSymbol(symbol, build_name, symbol, inst.GUID, "winona_battery_low")
            end
        end
    end
    for _, symbol in ipairs(winona_battery_low_skin_symbols) do
        inst.AnimState:OverrideItemSkinSymbol(symbol, build_name, symbol, inst.GUID, "winona_battery_low")
    end
end
function winona_battery_low_clear_fn(inst)
    if inst.prefab == "winona_battery_low_item" then
        winona_battery_low_item_clear_fn(inst)
        return
    end

    for _, symbol in ipairs(winona_battery_low_skin_symbols) do
        inst.AnimState:ClearOverrideSymbol(symbol)
    end
end
local function winona_battery_low_item_filter(skin_name)
    if not skin_name:find("_item") then
        skin_name = skin_name:gsub("winonabattery_low", "winonabattery_low_item")
    end
    return skin_name
end
function winona_battery_low_item_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "winona_battery_low_item", winona_battery_low_item_filter)
end
function winona_battery_low_item_clear_fn(inst)
    basic_clear_fn(inst, "winona_battery_low")
end

local winona_catapult_skin_symbols = {
    "wire",
    "scoop",
    "led_parts",
    "cog",
    "light",
    "base_bottom", "base_back", "base",
    "arm",
    "burnt1", "burnt2", "burnt3", "burnt4",
    "burnt5", "burnt6", "burnt7",
}
function winona_catapult_init_fn(inst, build_name)
    if inst.prefab == "winona_catapult_item" then
        winona_catapult_item_init_fn(inst, build_name)
        return
    end

    if inst.prefab == "winona_catapult_item_placer" and inst.components.placer then
        for _, v in pairs(inst.components.placer.linked) do
            for _, symbol in ipairs(winona_catapult_skin_symbols) do
                v.AnimState:OverrideItemSkinSymbol(symbol, build_name, symbol, inst.GUID, "winona_catapult")
            end
        end
    end
    for _, symbol in ipairs(winona_catapult_skin_symbols) do
        inst.AnimState:OverrideItemSkinSymbol(symbol, build_name, symbol, inst.GUID, "winona_catapult")
    end
    if TheWorld.ismastersim and not inst._wired then
        inst.AnimState:OverrideSymbol("wire", "winona_catapult", "dummy")
    end
end
function winona_catapult_clear_fn(inst)
    if inst.prefab == "winona_catapult_item" then
        winona_catapult_item_clear_fn(inst)
        return
    end

    for _, symbol in ipairs(winona_catapult_skin_symbols) do
        inst.AnimState:ClearOverrideSymbol(symbol)
    end
end
local function winona_catapult_item_filter(skin_name)
    if not skin_name:find("_item") then
        skin_name = skin_name:gsub("winona_catapult", "winona_catapult_item")
    end
    return skin_name
end
function winona_catapult_item_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "winona_catapult_item", winona_catapult_item_filter)
end
function winona_catapult_item_clear_fn(inst)
    basic_clear_fn(inst, "winona_catapult")
end

local winona_spotlight_skin_symbols = {
    "wire",
    "swivel",
    "light_tilt1", "light_tilt2",
    "light_base",
    "light",
    "leg1", "leg2", "leg3",
    "led_parts",
    "cap_OL",
    "bracket1", "bracket2",
    "b0", "b1", "b2", "b3", "b4",
    "b5", "b6", "b7", "b8", "b9",
    "b10", "b11", "b12", "b13",
}
function winona_spotlight_init_fn(inst, build_name)
    if inst.prefab == "winona_spotlight_item" then
        winona_spotlight_item_init_fn(inst, build_name)
        return
    end

    if inst.prefab == "winona_spotlight_item_placer" and inst.components.placer then
        for _, v in pairs(inst.components.placer.linked) do
            for _, symbol in ipairs(winona_spotlight_skin_symbols) do
                v.AnimState:OverrideItemSkinSymbol(symbol, build_name, symbol, inst.GUID, "winona_spotlight")
            end
        end
    end
    for _, symbol in ipairs(winona_spotlight_skin_symbols) do
        inst.AnimState:OverrideItemSkinSymbol(symbol, build_name, symbol, inst.GUID, "winona_spotlight")
    end
    if TheWorld.ismastersim and not inst._wired then
        inst.AnimState:OverrideSymbol("wire", "winona_spotlight", "dummy")
    end
    if inst._headinst then
        for _, symbol in ipairs(winona_spotlight_skin_symbols) do
            inst._headinst.AnimState:OverrideItemSkinSymbol(symbol, build_name, symbol, inst.GUID, "winona_spotlight")
        end
    end
end
function winona_spotlight_clear_fn(inst)
    if inst.prefab == "winona_spotlight_item" then
        winona_spotlight_item_clear_fn(inst)
        return
    end

    for _, symbol in ipairs(winona_spotlight_skin_symbols) do
        inst.AnimState:ClearOverrideSymbol(symbol)
    end
    if inst._headinst then
        for _, symbol in ipairs(winona_spotlight_skin_symbols) do
            inst._headinst.AnimState:ClearOverrideSymbol(symbol)
        end
    end
end
local function winona_spotlight_item_filter(skin_name)
    if not skin_name:find("_item") then
        skin_name = skin_name:gsub("winona_spotlight", "winona_spotlight_item")
    end
    return skin_name
end
function winona_spotlight_item_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "winona_spotlight_item", winona_spotlight_item_filter)
end
function winona_spotlight_item_clear_fn(inst)
    basic_clear_fn(inst, "winona_spotlight")
end

function boat_grass_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "seafarer_boat") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function boat_grass_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("seafarer_boat")
    inst.components.inventoryitem:ChangeImageName()
end
function boat_grass_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "boat_grass")
end
function boat_grass_clear_fn(inst)
    inst.AnimState:SetBuild("boat_grass")
end


function walkingplank_grass_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "boat_plank_grass_build")
end
function walkingplank_grass_clear_fn(inst, build_name)
    inst.AnimState:SetBuild("boat_plank_grass_build")
end

function winch_init_fn(inst, build_name)
    if inst.components.placer ~= nil then
        --Placers can run this on clients as well as servers
        inst.AnimState:SetSkin(build_name, "boat_winch")
        return
    elseif not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "boat_winch")
end
function winch_clear_fn(inst)
    inst.AnimState:SetBuild("boat_winch")
end

function ocean_trawler_init_fn(inst, build_name)
    inst.AnimState:OverrideSymbol("water_shadow", "ocean_trawler", "water_shadow")
    if inst.components.placer ~= nil then
        --Placers can run this on clients as well as servers
        inst.AnimState:SetSkin(build_name, "ocean_trawler")
        return
    elseif not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "ocean_trawler")
end
function ocean_trawler_clear_fn(inst)
    inst.AnimState:ClearOverrideSymbol("water_shadow")
    inst.AnimState:SetBuild("ocean_trawler")
end
function ocean_trawler_kit_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "ocean_trawler") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function ocean_trawler_kit_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("ocean_trawler")
    inst.components.inventoryitem:ChangeImageName()
end

hammer_init_fn = function(inst, build_name)
    if string.find( build_name, "_invisible") ~= nil then
        inst.components.floater.do_bank_swap = false
    end
    basic_init_fn( inst, build_name, "swap_hammer" )

    AddSkinSounds(inst)
end
hammer_clear_fn = function(inst)
    inst.components.floater.do_bank_swap = true
    basic_clear_fn(inst, "swap_hammer" )
    RemoveSkinSounds(inst)
end

torch_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "swap_torch" ) end
torch_clear_fn = function(inst) basic_clear_fn(inst, "swap_torch" ) end

lighter_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "lighter" ) end
lighter_clear_fn = function(inst) basic_clear_fn(inst, "lighter" ) end

spear_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "swap_spear" ) end
spear_clear_fn = function(inst) basic_clear_fn(inst, "swap_spear" ) end

waterballoon_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "waterballoon" ) end
waterballoon_clear_fn = function(inst) basic_clear_fn(inst, "waterballoon" ) end

spear_wathgrithr_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "swap_spear_wathgrithr" ) end
spear_wathgrithr_clear_fn = function(inst) basic_clear_fn(inst, "swap_spear_wathgrithr" ) end
spear_wathgrithr_lightning_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "spear_wathgrithr_lightning" ) end
spear_wathgrithr_lightning_clear_fn = function(inst) basic_clear_fn(inst, "spear_wathgrithr_lightning" ) end
local function RemoveChargedFrom(input)
    return input:gsub("_charged", "")
end

spear_wathgrithr_lightning_charged_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "spear_wathgrithr_lightning", RemoveChargedFrom )

    if not TheWorld.ismastersim then
        return
    end

    inst:SetFxOwner(inst._fxowner)
end

spear_wathgrithr_lightning_charged_clear_fn = function(inst)
    basic_clear_fn(inst, "spear_wathgrithr_lightning" )

    if not TheWorld.ismastersim then
        return
    end

    inst:SetFxOwner(inst._fxowner)
end

berrybush_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "berrybush" )

    inst.linked_skinname = "dug_"..build_name

    if inst.components.placer ~= nil then
        return -- No FX for placer...
    end

    local skin_fx = SKIN_FX_PREFAB[build_name]
    inst.vfx_fx = skin_fx and skin_fx[1] ~= nil and skin_fx[1]:len() > 0 and skin_fx[1] or nil
    if inst.vfx_fx ~= nil then
        if inst._vfx_fx_inst == nil then
            inst._vfx_fx_inst = SpawnPrefab(inst.vfx_fx)
            inst._vfx_fx_inst.entity:AddFollower()
            inst._vfx_fx_inst.entity:SetParent(inst.entity)
            inst._vfx_fx_inst.Follower:FollowSymbol(inst.GUID, "bush_berry_build", 0, 0, 0)
        end
    end
end

berrybush_clear_fn = function(inst)
    basic_clear_fn(inst, "berrybush")
    if inst._vfx_fx_inst ~= nil then
        if inst._vfx_fx_inst:IsValid() then
            inst._vfx_fx_inst:Remove()
        end
        inst._vfx_fx_inst = nil
    end

    inst.linked_skinname = nil
end

berrybush_waxed_clear_fn = berrybush_clear_fn

dug_berrybush_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "dug_berrybush" )
    inst.linked_skinname = build_name
end
dug_berrybush_clear_fn = function(inst)
    basic_clear_fn(inst, "berrybush" )
    inst.linked_skinname = nil
end

dug_berrybush_waxed_clear_fn = function(inst)
    dug_berrybush_clear_fn(inst)

    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem:ChangeImageName(inst.parentprefab)
    end
end

reskin_tool_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "reskin_tool" ) end
reskin_tool_clear_fn = function(inst) basic_clear_fn(inst, "reskin_tool" ) end

whip_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "whip" )

    if not TheWorld.ismastersim then
        return
    end

    AddSkinSounds(inst)
end
whip_clear_fn = function(inst)
    basic_clear_fn( inst, "whip" )
    RemoveSkinSounds(inst)
end


trident_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "trident")

    if not TheWorld.ismastersim then
        return
    end

    AddSkinSounds(inst)
end
trident_clear_fn = function(inst)
    basic_clear_fn(inst, "trident")
    RemoveSkinSounds(inst)
end

multitool_axe_pickaxe_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "multitool_axe_pickaxe") end
multitool_axe_pickaxe_clear_fn = function(inst) basic_clear_fn(inst, "multitool_axe_pickaxe") end

axe_init_fn = function(inst, build_name)
    if string.find( build_name, "_invisible") ~= nil then
        inst.components.floater.do_bank_swap = false
        --inst.components.floater:SetBankSwapOnFloat(true, -11, {sym_name = "axe01", sym_build = "swap_axe"})
    end
    basic_init_fn( inst, build_name, "axe" )
end
axe_clear_fn = function(inst)
    inst.components.floater.do_bank_swap = true
    basic_clear_fn(inst, "axe" )
end

farm_hoe_init_fn = function(inst, build_name)
    if string.find( build_name, "_invisible") ~= nil then
        inst.components.floater.do_bank_swap = false
    end
    basic_init_fn( inst, build_name, "quagmire_hoe" )
end
farm_hoe_clear_fn = function(inst)
    inst.components.floater.do_bank_swap = true
    basic_clear_fn(inst, "quagmire_hoe" )
end

golden_farm_hoe_init_fn = function(inst, build_name)
    if string.find( build_name, "_invisible") ~= nil then
        inst.components.floater.do_bank_swap = false
    end
    basic_init_fn( inst, build_name, "goldenhoe" )
end
golden_farm_hoe_clear_fn = function(inst)
    inst.components.floater.do_bank_swap = true
    basic_clear_fn(inst, "goldenhoe" )
end

razor_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "swap_razor" ) end
razor_clear_fn = function(inst) basic_clear_fn(inst, "swap_razor" ) end

goldenaxe_init_fn = function(inst, build_name)
    if string.find( build_name, "_invisible") ~= nil then
        inst.components.floater.do_bank_swap = false
    end
    basic_init_fn( inst, build_name, "goldenaxe" )
end
goldenaxe_clear_fn = function(inst)
    inst.components.floater.do_bank_swap = true
    basic_clear_fn(inst, "goldenaxe" )
end

pickaxe_init_fn = function(inst, build_name)
    if string.find( build_name, "_invisible") ~= nil then
        inst.components.floater.do_bank_swap = false
    end
    basic_init_fn( inst, build_name, "pickaxe" )
end
pickaxe_clear_fn = function(inst)
    inst.components.floater.do_bank_swap = true
    basic_clear_fn(inst, "pickaxe" )
end

pitchfork_init_fn = function(inst, build_name)
    if string.find( build_name, "_invisible") ~= nil then
        inst.components.floater.do_bank_swap = false
    end
    basic_init_fn( inst, build_name, "pitchfork" )
end
pitchfork_clear_fn = function(inst)
    inst.components.floater.do_bank_swap = true
    basic_clear_fn(inst, "pitchfork" )
end

goldenpitchfork_init_fn = function(inst, build_name)
    if string.find( build_name, "_invisible") ~= nil then
        inst.components.floater.do_bank_swap = false
    end
    basic_init_fn( inst, build_name, "goldenpitchfork" )
end
goldenpitchfork_clear_fn = function(inst)
    inst.components.floater.do_bank_swap = true
    basic_clear_fn(inst, "goldenpitchfork" )
end

goldenpickaxe_init_fn = function(inst, build_name)
    if string.find( build_name, "_invisible") ~= nil then
        inst.components.floater.do_bank_swap = false
    end
    basic_init_fn( inst, build_name, "goldenpickaxe" )
end
goldenpickaxe_clear_fn = function(inst)
    inst.components.floater.do_bank_swap = true
    basic_clear_fn(inst, "goldenpickaxe" )
end

shovel_init_fn = function(inst, build_name)
    if string.find( build_name, "_invisible") ~= nil then
        inst.components.floater.do_bank_swap = false
    end
    basic_init_fn( inst, build_name, "shovel" )
end
shovel_clear_fn = function(inst)
    inst.components.floater.do_bank_swap = true
    basic_clear_fn(inst, "shovel" )
end

goldenshovel_init_fn = function(inst, build_name)
    if string.find( build_name, "_invisible") ~= nil then
        inst.components.floater.do_bank_swap = false
    end
    basic_init_fn( inst, build_name, "goldenshovel" )
end
goldenshovel_clear_fn = function(inst)
    inst.components.floater.do_bank_swap = true
    basic_clear_fn(inst, "goldenshovel" )
end

umbrella_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "umbrella" ) end
umbrella_clear_fn = function(inst) basic_clear_fn(inst, "umbrella" ) end

oceanfishingrod_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "fishingrod_ocean" ) end
oceanfishingrod_clear_fn = function(inst) basic_clear_fn(inst, "fishingrod_ocean" ) end

fishingrod_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "fishingrod") end
fishingrod_clear_fn = function(inst) basic_clear_fn(inst, "fishingrod") end

local generic_amulet_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "amulets")
    if not TheWorld.ismastersim then
        return
    end
    AddSkinSounds(inst)
end
local generic_amulet_clear_fn = function(inst)
    basic_clear_fn(inst, "amulets")
    RemoveSkinSounds(inst)
end
blueamulet_init_fn = generic_amulet_init_fn
blueamulet_clear_fn = generic_amulet_clear_fn
greenamulet_init_fn = generic_amulet_init_fn
greenamulet_clear_fn = generic_amulet_clear_fn
orangeamulet_init_fn = generic_amulet_init_fn
orangeamulet_clear_fn = generic_amulet_clear_fn
purpleamulet_init_fn = generic_amulet_init_fn
purpleamulet_clear_fn = generic_amulet_clear_fn
amulet_init_fn = generic_amulet_init_fn
amulet_clear_fn = generic_amulet_clear_fn
yellowamulet_init_fn = generic_amulet_init_fn
yellowamulet_clear_fn = generic_amulet_clear_fn

beargerfur_sack_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "beargerfur_sack")
    if not TheWorld.ismastersim then
        return
    end
    AddSkinSounds(inst)
end
beargerfur_sack_clear_fn = function(inst)
    basic_clear_fn(inst, "beargerfur_sack")
    RemoveSkinSounds(inst)
end

flotationcushion_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "flotationcushion")
end
flotationcushion_clear_fn = function(inst, build_name)
    basic_clear_fn(inst, "flotationcushion")
end

bookstation_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "bookstation")
end
bookstation_clear_fn = function(inst, build_name)
    basic_clear_fn(inst, "bookstation")
end

sisturn_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "sisturn")
    if not TheWorld.ismastersim then
        return
    end
    AddSkinSounds(inst)
    --(Omar) NOTE: Remember placers get skins too! Placer doesn't have `UpdateFlowerDecor`!
    if inst.UpdateFlowerDecor then
        inst:UpdateFlowerDecor()
    end
end
sisturn_clear_fn = function(inst)
    basic_clear_fn(inst, "sisturn")
    RemoveSkinSounds(inst)
    if inst.UpdateFlowerDecor then
        inst:UpdateFlowerDecor()
    end
end

lucy_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "Lucy_axe")
    if not TheWorld.ismastersim then
        return
    end
    AddSkinSounds(inst)
end
lucy_clear_fn = function(inst)
    basic_clear_fn(inst, "Lucy_axe")
    RemoveSkinSounds(inst)
end
brush_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "beefalobrush")
end
brush_clear_fn = function(inst)
    basic_clear_fn(inst, "beefalobrush")
end
cartographydesk_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "cartography_desk")
    if inst.components.placer == nil and not inst:HasTag("burnt") then
        local skin_fx = SKIN_FX_PREFAB[build_name]
        if skin_fx ~= nil then
            if skin_fx[1] ~= nil then
                inst.glow_fx = SpawnPrefab(skin_fx[1])
                inst.glow_fx.entity:SetParent(inst.entity)
                inst.glow_fx.AnimState:OverrideItemSkinSymbol("glow", build_name, "glow", inst.GUID, "cartography_desk")
            end
        end
    end
end
cartographydesk_clear_fn = function(inst)
    basic_clear_fn(inst, "cartography_desk")
end

townportal_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "townportal")
    if not TheWorld.ismastersim then
        return
    end
    AddSkinSounds(inst)
end
townportal_clear_fn = function(inst)
    basic_clear_fn(inst, "townportal")
    RemoveSkinSounds(inst)
end

nightlight_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "nightmare_torch")
    if not TheWorld.ismastersim then
        return
    end
    AddSkinSounds(inst)
end
nightlight_clear_fn = function(inst)
    basic_clear_fn(inst, "nightmare_torch")
    RemoveSkinSounds(inst)
end

wx78_scanner_init_fn = function(inst, build_name)
    inst.linked_skinname = build_name
    basic_init_fn(inst, build_name, "wx_scanner")
    if inst.components.inventoryitem then
        inst.components.inventoryitem:ChangeImageName(build_name .. "_item")
    end
    if not TheWorld.ismastersim then
        return
    end
    AddSkinSounds(inst)
end
wx78_scanner_clear_fn = function(inst)
    inst.linked_skinname = nil
    basic_clear_fn(inst, "wx_scanner")
    RemoveSkinSounds(inst)
end
wx78_scanner_item_init_fn = wx78_scanner_init_fn
wx78_scanner_item_clear_fn = wx78_scanner_clear_fn
wx78_scanner_succeeded_init_fn = wx78_scanner_init_fn
wx78_scanner_succeeded_clear_fn = wx78_scanner_clear_fn

wx78_drone_scout_init_fn = function(inst, build_name)
	basic_init_fn(inst, build_name, "wx78_drone_scout")
	if not TheWorld.ismastersim then
		return
	end
	inst:OnDroneScoutSkinChanged(build_name)
end

wx78_drone_scout_clear_fn = function(inst)
	basic_clear_fn(inst, "wx78_drone_scout")
	inst:OnDroneScoutSkinChanged(nil)
end

wx78_drone_delivery_init_fn = function(inst, build_name)
	inst.linked_skinname = build_name:gsub("wx78_dronedelivery", "wx78_dronedelivery_item")
	if inst.components.placer == nil and not TheWorld.ismastersim then
		return
	end
	inst.AnimState:SetSkin(build_name, "wx78_drone_delivery")
end
wx78_drone_delivery_clear_fn = function(inst)
	inst.linked_skinname = nil
	inst.AnimState:SetBuild("wx78_drone_delivery")
end

wx78_drone_delivery_item_init_fn = function(inst, build_name)
	inst.linked_skinname = build_name
	if not TheWorld.ismastersim then
		return
	end
	inst.AnimState:SetSkin(build_name, "wx78_drone_delivery")
	inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
wx78_drone_delivery_item_clear_fn = function(inst)
	inst.linked_skinname = nil
	inst.AnimState:SetBuild("wx78_drone_delivery")
	inst.components.inventoryitem:ChangeImageName()
end


wx78_drone_delivery_small_init_fn = function(inst, build_name)
	inst.linked_skinname = build_name:gsub("wx78_dronedeliverysmall", "wx78_dronedeliverysmall_item")
	if inst.components.placer == nil and not TheWorld.ismastersim then
		return
	end
	inst.AnimState:SetSkin(build_name, "wx78_drone_delivery_small")
end
wx78_drone_delivery_small_clear_fn = function(inst)
	inst.linked_skinname = nil
	inst.AnimState:SetBuild("wx78_drone_delivery_small")
end


wx78_drone_delivery_small_item_init_fn = function(inst, build_name)
	inst.linked_skinname = build_name
	if not TheWorld.ismastersim then
		return
	end
	inst.AnimState:SetSkin(build_name, "wx78_drone_delivery_small")
	inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
wx78_drone_delivery_small_item_clear_fn = function(inst)
	inst.linked_skinname = nil
	inst.AnimState:SetBuild("wx78_drone_delivery_small")
	inst.components.inventoryitem:ChangeImageName()
end


wx78_drone_zap_init_fn = function(inst, build_name)
	inst.linked_skinname = build_name
	if not TheWorld.ismastersim then
		return
	end
	inst.AnimState:SetSkin(build_name, "wx78_drone_zap")
	if inst.OnDroneZapSkinChanged then
		inst:OnDroneZapSkinChanged(build_name)
	end
end
wx78_drone_zap_clear_fn = function(inst)
	inst.linked_skinname = nil
	inst.AnimState:SetBuild("wx78_drone_zap")
	if inst.OnDroneZapSkinChanged then
		inst:OnDroneZapSkinChanged(nil)
	end
end
wx78_drone_zap_remote_init_fn = wx78_drone_zap_init_fn
wx78_drone_zap_remote_clear_fn = wx78_drone_zap_clear_fn


wx78_shadowdrone_harvester_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "wx78_shadowdrone_harvester")
end
wx78_shadowdrone_harvester_clear_fn = function(inst)
    basic_clear_fn(inst, "wx78_shadowdrone_harvester")
end
wx78_shadowdrone_debuffer_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "wx78_shadowdrone_debuffer")
end
wx78_shadowdrone_debuffer_clear_fn = function(inst)
    basic_clear_fn(inst, "wx78_shadowdrone_debuffer")
end


wx78_moduleremover_init_fn = function(inst, build_name)
	basic_init_fn(inst, build_name, "wx78_moduleremover")
end
wx78_moduleremover_clear_fn = function(inst)
	basic_clear_fn(inst, "wx78_moduleremover")
end

portableblender_init_fn = function(inst, build_name)
    inst.linked_skinname = build_name
    basic_init_fn(inst, build_name, "portable_blender")
    if inst.components.inventoryitem then
        inst.components.inventoryitem:ChangeImageName(build_name .. "_item")
    end
end
portableblender_clear_fn = function(inst)
    inst.linked_skinname = nil
    basic_clear_fn(inst, "portable_blender")
end
portableblender_item_init_fn = portableblender_init_fn
portableblender_item_clear_fn = portableblender_clear_fn

portablecookpot_init_fn = function(inst, build_name)
    inst.linked_skinname = build_name
    basic_init_fn(inst, build_name, "portable_cook_pot")
    if inst.components.inventoryitem then
        inst.components.inventoryitem:ChangeImageName(build_name .. "_item")
    end
end
portablecookpot_clear_fn = function(inst)
    inst.linked_skinname = nil
    basic_clear_fn(inst, "portable_cook_pot")
end
portablecookpot_item_init_fn = portablecookpot_init_fn
portablecookpot_item_clear_fn = portablecookpot_clear_fn

portablespicer_init_fn = function(inst, build_name)
    inst.linked_skinname = build_name
    basic_init_fn(inst, build_name, "portable_spicer")
    if inst.components.inventoryitem then
        inst.components.inventoryitem:ChangeImageName(build_name .. "_item")
    end
end
portablespicer_clear_fn = function(inst)
    inst.linked_skinname = nil
    basic_clear_fn(inst, "portable_spicer")
end
portablespicer_item_init_fn = portablespicer_init_fn
portablespicer_item_clear_fn = portablespicer_clear_fn

slingshot_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "slingshot")
	if not TheWorld.ismastersim then
		return
	end
	inst:OnSlingshotSkinChanged(build_name)
end
slingshot_clear_fn = function(inst)
    basic_clear_fn(inst, "slingshot")
	inst:OnSlingshotSkinChanged(nil)
end
slingshotex_init_fn = slingshot_init_fn
slingshot999ex_init_fn = slingshot_init_fn
slingshot2_init_fn = slingshot_init_fn
slingshot2ex_init_fn = slingshot_init_fn
slingshotex_clear_fn = slingshot_clear_fn
slingshot999ex_clear_fn = slingshot_clear_fn
slingshot2_clear_fn = slingshot_clear_fn
slingshot2ex_clear_fn = slingshot_clear_fn

wobysmall_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "pupington_woby_build")
    if not TheWorld.ismastersim then
        return
    end
	inst:OnWobySkinChanged(build_name)
end
wobysmall_clear_fn = function(inst)
    basic_clear_fn(inst, "pupington_woby_build")
	inst:OnWobySkinChanged(nil)
end
wobybig_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "woby_big_build")
    if not TheWorld.ismastersim then
        return
    end
	inst:OnWobySkinChanged(build_name)
end
wobybig_clear_fn = function(inst)
    basic_clear_fn(inst, "woby_big_build")
	inst:OnWobySkinChanged(nil)
end

trunkvest_summer_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "armor_trunkvest_summer") end
trunkvest_summer_clear_fn = function(inst) basic_clear_fn(inst, "armor_trunkvest_summer") end
trunkvest_winter_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "armor_trunkvest_winter") end
trunkvest_winter_clear_fn = function(inst) basic_clear_fn(inst, "armor_trunkvest_winter") end

book_brimstone_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "books") end
book_brimstone_clear_fn = function(inst) basic_clear_fn(inst, "books") end
book_temperature_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "books") end
book_temperature_clear_fn = function(inst) basic_clear_fn(inst, "books") end
book_research_station_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "books") end
book_research_station_clear_fn = function(inst) basic_clear_fn(inst, "books") end
book_silviculture_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "books") end
book_silviculture_clear_fn = function(inst) basic_clear_fn(inst, "books") end
book_sleep_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "books") end
book_sleep_clear_fn = function(inst) basic_clear_fn(inst, "books") end
book_web_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "books") end
book_web_clear_fn = function(inst) basic_clear_fn(inst, "books") end

ruinsrelic_chair_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "ruins_chair") end
ruinsrelic_chair_clear_fn = function(inst) basic_clear_fn(inst, "ruins_chair") end

bedroll_furry_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "swap_bedroll_furry" ) end
bedroll_furry_clear_fn = function(inst) basic_clear_fn(inst, "swap_bedroll_furry" ) end

featherfan_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "fan" ) end
featherfan_clear_fn = function(inst) basic_clear_fn(inst, "fan" ) end

armordragonfly_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "torso_dragonfly" ) end
armordragonfly_clear_fn = function(inst) basic_clear_fn(inst, "torso_dragonfly" ) end

armorgrass_init_fn =  function(inst, build_name) basic_init_fn( inst, build_name, "armor_grass" ) end
armorgrass_clear_fn = function(inst) basic_clear_fn(inst, "armor_grass" ) end

armormarble_init_fn =  function(inst, build_name) basic_init_fn( inst, build_name, "armor_marble" ) end
armormarble_clear_fn = function(inst) basic_clear_fn(inst, "armor_marble" ) end

armorwood_init_fn =  function(inst, build_name) basic_init_fn( inst, build_name, "armor_wood") end
armorwood_clear_fn = function(inst) basic_clear_fn(inst, "armor_wood" ) end

armorruins_init_fn =  function(inst, build_name) basic_init_fn( inst, build_name, "armor_ruins" ) end
armorruins_clear_fn = function(inst) basic_clear_fn(inst, "armor_ruins" ) end

armor_sanity_init_fn =  function(inst, build_name) basic_init_fn( inst, build_name, "armor_sanity" ) end
armor_sanity_clear_fn = function(inst) basic_clear_fn(inst, "armor_sanity" ) end

armorskeleton_init_fn =  function(inst, build_name) basic_init_fn( inst, build_name, "armor_skeleton" ) end
armorskeleton_clear_fn = function(inst) basic_clear_fn(inst, "armor_skeleton" ) end

armordreadstone_init_fn =  function(inst, build_name) basic_init_fn( inst, build_name, "armor_dreadstone" ) end
armordreadstone_clear_fn = function(inst) basic_clear_fn(inst, "armor_dreadstone" ) end

beargervest_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "torso_bearger" ) end
beargervest_clear_fn = function(inst) basic_clear_fn(inst, "torso_bearger" ) end

reflectivevest_init_fn =  function(inst, build_name) basic_init_fn( inst, build_name, "torso_reflective" ) end
reflectivevest_clear_fn = function(inst) basic_clear_fn(inst, "torso_reflective" ) end

monkey_mediumhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_monkey_medium" ) end
monkey_mediumhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_monkey_medium" ) end

monkey_smallhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_monkey_small" ) end
monkey_smallhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_monkey_small" ) end

hivehat_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "hat_hive" )
    inst:AddOrRemoveTag("regaljoker", build_name == "hivehat_joker")
end
hivehat_clear_fn = function(inst)
    basic_clear_fn(inst, "hat_hive" )
    inst:RemoveTag("regaljoker")
end

tophat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_top" ) end
tophat_clear_fn = function(inst) basic_clear_fn(inst, "hat_top" ) end

flowerhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_flower" ) end
flowerhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_flower" ) end

strawhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_straw" ) end
strawhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_straw" ) end

walrushat_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "hat_walrus" )

    if not TheWorld.ismastersim then
        return
    end

    AddSkinSounds(inst)
end
walrushat_clear_fn = function(inst)
    basic_clear_fn(inst, "hat_walrus" )
    
    RemoveSkinSounds(inst)
end

winterhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_winter" ) end
winterhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_winter" ) end

catcoonhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_catcoon" ) end
catcoonhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_catcoon" ) end

rainhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_rain" ) end
rainhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_rain" ) end

minerhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_miner" ) end
minerhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_miner" ) end

footballhat_init_fn = function(inst, build_name, opentop)
    basic_init_fn(inst, build_name, "hat_football")

    if opentop then
        inst:AddTag("open_top_hat")
    end

    if not TheWorld.ismastersim then
        return
    end

    AddSkinSounds(inst)
end
footballhat_clear_fn = function(inst)
    basic_clear_fn(inst, "hat_football")

    inst:RemoveTag("open_top_hat")

    RemoveSkinSounds(inst)
end

featherhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_feather" ) end
featherhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_feather" ) end

beehat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_bee" ) end
beehat_clear_fn = function(inst) basic_clear_fn(inst, "hat_bee" ) end

watermelonhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_watermelon" ) end
watermelonhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_watermelon" ) end

beefalohat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_beefalo" ) end
beefalohat_clear_fn = function(inst) basic_clear_fn(inst, "hat_beefalo" ) end

eyebrellahat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_eyebrella" ) end
eyebrellahat_clear_fn = function(inst) basic_clear_fn(inst, "hat_eyebrella" ) end

earmuffshat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_earmuffs" ) end
earmuffshat_clear_fn = function(inst) basic_clear_fn(inst, "hat_earmuffs" ) end

ruinshat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_ruins" ) end
ruinshat_clear_fn = function(inst) basic_clear_fn(inst, "hat_ruins" ) end

walterhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_walter" ) end
walterhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_walter" ) end

alterguardianhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_alterguardian" ) end
alterguardianhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_alterguardian" ) end

skeletonhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_skeleton" ) end
skeletonhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_skeleton" ) end

dreadstonehat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_dreadstone" ) end
dreadstonehat_clear_fn = function(inst) basic_clear_fn(inst, "hat_dreadstone" ) end

researchlab3_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "researchlab3" ) end
researchlab3_clear_fn = function(inst) basic_clear_fn(inst, "researchlab3" ) end

mushroom_light_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "mushroom_light" ) end
mushroom_light_clear_fn = function(inst) basic_clear_fn(inst, "mushroom_light" ) end

mushroom_light2_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "mushroom_light2" ) end
mushroom_light2_clear_fn = function(inst) basic_clear_fn(inst, "mushroom_light2" ) end

tent_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "tent" ) end
tent_clear_fn = function(inst) basic_clear_fn(inst, "tent" ) end

critterlab_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "critterlab" ) end
critterlab_clear_fn = function(inst) basic_clear_fn(inst, "critterlab" ) end

rainometer_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "rain_meter" ) end
rainometer_clear_fn = function(inst) basic_clear_fn(inst, "rain_meter" ) end

winterometer_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "winter_meter" ) end
winterometer_clear_fn = function(inst) basic_clear_fn(inst, "winter_meter" ) end

tacklestation_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "tackle_station" ) end
tacklestation_clear_fn = function(inst) basic_clear_fn(inst, "tackle_station" ) end

lightning_rod_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "lightning_rod" ) end
lightning_rod_clear_fn = function(inst) basic_clear_fn(inst, "lightning_rod" ) end

arrowsign_post_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "sign_arrow_post" ) end
arrowsign_post_clear_fn = function(inst) basic_clear_fn(inst, "sign_arrow_post" ) end

treasurechest_init_fn = function(inst, build_name)
    if inst.components.placer then
        basic_init_fn(inst, build_name, "treasure_chest") -- NOTES(JBK): Chests can not be built as upgraded form.
        return
    elseif not TheWorld.ismastersim then
        return
    end

    if inst._chestupgrade_stacksize then
        basic_init_fn(inst, build_name:gsub("treasurechest_", "treasurechest_upgraded_"), "treasure_chest_upgraded")
    else
        basic_init_fn(inst, build_name, "treasure_chest")
    end

    AddSkinSounds(inst)
end
treasurechest_clear_fn = function(inst)
    if inst._chestupgrade_stacksize then
        basic_clear_fn(inst, "treasure_chest_upgraded")
    else
        basic_clear_fn(inst, "treasure_chest")
    end

    RemoveSkinSounds(inst)
end

dragonflychest_init_fn = function(inst, build_name)
    if inst.components.placer then
        basic_init_fn(inst, build_name, "dragonfly_chest") -- NOTES(JBK): Chests can not be built as upgraded form.
        return
    elseif not TheWorld.ismastersim then
        return
    end

    if inst._chestupgrade_stacksize then
        basic_init_fn(inst, build_name:gsub("dragonflychest_", "dragonflychest_upgraded_"), "dragonfly_chest_upgraded")
    else
        basic_init_fn(inst, build_name, "dragonfly_chest")
    end

    AddSkinSounds(inst)
end
dragonflychest_clear_fn = function(inst)
    if inst._chestupgrade_stacksize then
        basic_clear_fn(inst, "dragonfly_chest_upgraded")
    else
        basic_clear_fn(inst, "dragonfly_chest")
    end

    RemoveSkinSounds(inst)
end

wardrobe_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "wardrobe" ) end
wardrobe_clear_fn = function(inst) basic_clear_fn(inst, "wardrobe" ) end

fish_box_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "fish_box" ) end
fish_box_clear_fn = function(inst) basic_clear_fn(inst, "fish_box" ) end

sculptingtable_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "sculpting_station" ) end
sculptingtable_clear_fn = function(inst) basic_clear_fn(inst, "sculpting_station" ) end

endtable_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "stagehand" ) end
endtable_clear_fn = function(inst) basic_clear_fn(inst, "stagehand" ) end

dragonflyfurnace_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "dragonfly_furnace" ) end
dragonflyfurnace_clear_fn = function(inst) basic_clear_fn(inst, "dragonfly_furnace" ) end

birdcage_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "bird_cage" ) end
birdcage_clear_fn = function(inst) basic_clear_fn(inst, "bird_cage" ) end

meatrack_init_fn = function(inst, build_name)
	basic_init_fn(inst, build_name, "meat_rack")
	if not TheWorld.ismastersim then
		return
	end
	if inst.OnMeatRackSkinChanged then
		inst:OnMeatRackSkinChanged(build_name)
	end
end
meatrack_clear_fn = function(inst)
	basic_clear_fn(inst, "meat_rack")
	if inst.OnMeatRackSkinChanged then
		inst:OnMeatRackSkinChanged(nil)
	end
end
meatrack_hermit_init_fn = function(inst, build_name)
	basic_init_fn(inst, build_name, "meatrack_hermit")
	if not TheWorld.ismastersim then
		return
	end
	if inst.OnMeatRackSkinChanged then
		inst:OnMeatRackSkinChanged(build_name)
	end
end
meatrack_hermit_clear_fn = function(inst)
	basic_clear_fn(inst, "meatrack_hermit")
	if inst.OnMeatRackSkinChanged then
		inst:OnMeatRackSkinChanged(nil)
	end
end
meatrack_hermit_multi_init_fn = function(inst, build_name)
	basic_init_fn(inst, build_name, "meatrack_hermit_multi")
	if not TheWorld.ismastersim then
		return
	end
	if inst.OnMeatRackSkinChanged then
		inst:OnMeatRackSkinChanged(build_name)
	end
end
meatrack_hermit_multi_clear_fn = function(inst)
	basic_clear_fn(inst, "meatrack_hermit_multi")
	if inst.OnMeatRackSkinChanged then
		inst:OnMeatRackSkinChanged(nil)
	end
end

beebox_hermit_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "bee_box_hermitcrab" ) end
beebox_hermit_clear_fn = function(inst) basic_clear_fn(inst, "bee_box_hermitcrab" ) end

beebox_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "bee_box" ) end
beebox_clear_fn = function(inst) basic_clear_fn(inst, "bee_box" ) end

beemine_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "bee_mine" ) end
beemine_clear_fn = function(inst) basic_clear_fn(inst, "bee_mine" ) end

trap_teeth_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "trap_teeth" ) end
trap_teeth_clear_fn = function(inst) basic_clear_fn(inst, "trap_teeth" ) end

trap_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "trap" ) end
trap_clear_fn = function(inst) basic_clear_fn(inst, "trap" ) end

birdtrap_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "birdtrap" ) end
birdtrap_clear_fn = function(inst) basic_clear_fn(inst, "birdtrap" ) end

grass_umbrella_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "parasol" ) end
grass_umbrella_clear_fn = function(inst) basic_clear_fn(inst, "parasol" ) end

saltbox_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "saltbox" ) end
saltbox_clear_fn = function(inst) basic_clear_fn(inst, "saltbox" ) end

oar_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "oar" ) end
oar_clear_fn = function(inst) basic_clear_fn(inst, "oar" ) end

oar_driftwood_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "oar_driftwood" ) end
oar_driftwood_clear_fn = function(inst) basic_clear_fn(inst, "oar_driftwood" ) end

wateringcan_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "wateringcan" ) end
wateringcan_clear_fn = function(inst) basic_clear_fn(inst, "wateringcan" ) end

seedpouch_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "seedpouch" ) end
seedpouch_clear_fn = function(inst) basic_clear_fn(inst, "seedpouch" ) end

seafaring_prototyper_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "seafaring_prototyper" ) end
seafaring_prototyper_clear_fn = function(inst) basic_clear_fn(inst, "seafaring_prototyper" ) end

tacklecontainer_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "tacklecontainer" ) end
tacklecontainer_clear_fn = function(inst) basic_clear_fn(inst, "tacklecontainer" ) end

supertacklecontainer_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "supertacklecontainer" ) end
supertacklecontainer_clear_fn = function(inst) basic_clear_fn(inst, "supertacklecontainer" ) end

mermhouse_crafted_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "mermhouse_crafted" ) end
mermhouse_crafted_clear_fn = function(inst) basic_clear_fn(inst, "mermhouse_crafted" ) end

mermwatchtower_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "merm_guard_tower" ) end
mermwatchtower_clear_fn = function(inst) basic_clear_fn(inst, "merm_guard_tower" ) end

mermhat_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "hat_merm" ) end
mermhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_merm" ) end

resurrectionstone_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "resurrection_stone" ) end
resurrectionstone_clear_fn = function(inst) basic_clear_fn(inst, "resurrection_stone" ) end

sanityrock_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "blocker_sanity" ) end
sanityrock_clear_fn = function(inst) basic_clear_fn(inst, "blocker_sanity" ) end

insanityrock_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "blocker_sanity" ) end
insanityrock_clear_fn = function(inst) basic_clear_fn(inst, "blocker_sanity" ) end

lunarplanthat_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "hat_lunarplant") end
lunarplanthat_clear_fn = function(inst) basic_clear_fn(inst, "hat_lunarplant") end

armor_lunarplant_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "armor_lunarplant") end
armor_lunarplant_clear_fn = function(inst) basic_clear_fn(inst, "armor_lunarplant") end

armor_lunarplant_husk_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "armor_lunarplant_husk") end
armor_lunarplant_husk_clear_fn = function(inst) basic_clear_fn(inst, "armor_lunarplant_husk") end

wagdrone_rolling_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "wagdrone_rolling") end
wagdrone_rolling_clear_fn = function(inst) basic_clear_fn(inst, "wagdrone_rolling") end

thurible_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "thurible")
    if inst._body then
        inst._body.AnimState:SetSkin(build_name, "thurible")
    end
end
thurible_clear_fn = function(inst)
    basic_clear_fn(inst, "thurible")
    if inst._body then
        inst._body.AnimState:SetBuild("thurible")
    end
end

voidclothhat_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "hat_voidcloth") end
voidclothhat_clear_fn = function(inst) basic_clear_fn(inst, "hat_voidcloth") end

armor_voidcloth_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "armor_voidcloth") end
armor_voidcloth_clear_fn = function(inst) basic_clear_fn(inst, "armor_voidcloth") end

armor_rocky_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "armor_rocky") end
armor_rocky_clear_fn = function(inst) basic_clear_fn(inst, "armor_rocky") end

bat_bosscorpsehat_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "hat_bat_bosscorpse") end
bat_bosscorpsehat_clear_fn = function(inst) basic_clear_fn(inst, "hat_bat_bosscorpse") end

king_cane_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "king_cane")
    if inst.fx then
        inst.fx.AnimState:OverrideItemSkinSymbol("swap_king_cane_art", build_name, "swap_king_cane_art", inst.GUID, "king_cane")
        inst.fx.AnimState:OverrideItemSkinSymbol("king_cane01", build_name, "king_cane01", inst.GUID, "king_cane")
    end
    if inst.gem then
        inst.components.inventoryitem:ChangeImageName(build_name .. "_" .. inst.gem)
    else
        inst.components.inventoryitem:ChangeImageName(build_name)
    end
end
king_cane_clear_fn = function(inst)
    basic_clear_fn(inst, "king_cane")
    if inst.fx then
        inst.fx.AnimState:ClearOverrideSymbol("swap_king_cane_art")
        inst.fx.AnimState:ClearOverrideSymbol("king_cane01")
    end
    if inst.gem then
        inst.components.inventoryitem:ChangeImageName("king_cane_" .. inst.gem)
    else
        inst.components.inventoryitem:ChangeImageName("king_cane")
    end
end

queen_torch_init_fn = function(inst, build_name) basic_init_fn(inst, build_name, "queen_torch") end
queen_torch_clear_fn = function(inst) basic_clear_fn(inst, "queen_torch") end

--------------------------------------------------------------------------
--[[ rabbithouse skin functions ]]
--------------------------------------------------------------------------
rabbithouse_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "rabbit_house" )

    if inst.components.placer == nil and not inst:HasTag("burnt") then
        local skin_fx = SKIN_FX_PREFAB[build_name]
        if skin_fx ~= nil then
            if skin_fx[1] ~= nil then
                inst.glow_fx = SpawnPrefab(skin_fx[1])
                inst.glow_fx.entity:SetParent(inst.entity)
                inst.glow_fx.AnimState:OverrideItemSkinSymbol("glow", build_name, "glow", inst.GUID, "rabbit_house")
            end
        end
    end
end
rabbithouse_clear_fn = function(inst)
    basic_clear_fn(inst, "rabbit_house" )

    if inst.glow_fx ~= nil then
        inst.glow_fx:Remove()
        inst.glow_fx = nil
    end
end

--------------------------------------------------------------------------
--[[ cavein boulder skin functions ]]
--------------------------------------------------------------------------
cavein_boulder_init_fn = function(inst, build_name)
    inst.AnimState:ClearOverrideSymbol("swap_boulder")
    inst.components.symbolswapdata:SetData(build_name, "swap_boulder", true)
    basic_init_fn( inst, build_name, "swap_cavein_boulder" )
end
cavein_boulder_clear_fn = function(inst)
    inst:SetVariation( inst.variation, true )
    basic_clear_fn(inst, "swap_cavein_boulder" )
end

--------------------------------------------------------------------------
--[[ Stagehand skin functions ]]
--------------------------------------------------------------------------
stagehand_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "stagehand" )
    inst.AnimState:OverrideSymbol("stagehand_fingers", "stagehand", "stagehand_fingers")
    inst.AnimState:OverrideSymbol("fx", "stagehand", "fx")
    inst.AnimState:OverrideSymbol("dark_spew", "stagehand", "dark_spew")
end
stagehand_clear_fn = function(inst)
    basic_clear_fn(inst, "stagehand" )
    inst.AnimState:ClearOverrideSymbol("stagehand_fingers")
    inst.AnimState:ClearOverrideSymbol("fx")
    inst.AnimState:ClearOverrideSymbol("dark_spew")
end



--------------------------------------------------------------------------
--[[ Wormhole skin functions ]]
--------------------------------------------------------------------------
wormhole_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "teleporter_worm_build" )
    inst.MiniMapEntity:SetIcon(build_name .. ".png")
end
wormhole_clear_fn = function(inst)
    basic_clear_fn(inst, "teleporter_worm_build" )
    inst.MiniMapEntity:SetIcon("wormhole.png")
end


--------------------------------------------------------------------------
--[[ cave skin functions ]]
--------------------------------------------------------------------------
cave_entrance_init_fn = function(inst, build_name)
    inst.linked_skinname = build_name  --hack that relies on the build name to match the linked skinname --string.gsub(build_name, "cave_entrance_", "cave_entrance_open_")
    basic_init_fn( inst, build_name, "cave_entrance" )
end
cave_entrance_clear_fn = function(inst)
    inst.linked_skinname = nil
    basic_clear_fn(inst, "cave_entrance" )
end
cave_entrance_open_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "cave_entrance" )
end
cave_entrance_open_clear_fn = function(inst)
    basic_clear_fn(inst, "cave_entrance" )
end
cave_exit_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "cave_exit" )
end
cave_exit_clear_fn = function(inst)
    basic_clear_fn(inst, "cave_exit" )
end

--------------------------------------------------------------------------
--[[ gravestone skin functions ]]
--------------------------------------------------------------------------
gravestone_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "gravestones" )
    if not TheWorld.ismastersim then
        return
    end
    local number = tonumber(build_name:sub(-1)) or 1
    inst.AnimState:PlayAnimation("grave" .. number)
end
gravestone_clear_fn = function(inst)
    basic_clear_fn(inst, "gravestones" )
    local number = inst.random_stone_choice or 1
    inst.AnimState:PlayAnimation("grave" .. number)
end
dug_gravestone_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "gravestones" )
end
dug_gravestone_clear_fn = function(inst)
    basic_clear_fn(inst, "gravestones" )
    inst.components.inventoryitem:ChangeImageName("dug_gravestone" .. (tostring(inst.random_stone_choice) == "1" and "" or inst.random_stone_choice))
end

--------------------------------------------------------------------------
--[[ pottedfern skin functions ]]
--------------------------------------------------------------------------
pottedfern_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "cave_ferns_potted")
    inst.Transform:SetEightFaced()
    inst.AnimState:PlayAnimation("c")
end
pottedfern_clear_fn = function(inst)
    basic_clear_fn(inst, "cave_ferns_potted")
    inst.Transform:SetNoFaced()
    inst.AnimState:PlayAnimation(inst.animname)
end

--------------------------------------------------------------------------
--[[ siesta hut skin functions ]]
--------------------------------------------------------------------------
siestahut_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "siesta_canopy" )

    if not inst.components.placer then
        local skin_fx = SKIN_FX_PREFAB[build_name] --build_name is prefab name for siesta hut
        if skin_fx ~= nil then
            inst.vfx_fx = skin_fx[1] ~= nil and skin_fx[1]:len() > 0 and skin_fx[1] or nil
            if inst.vfx_fx ~= nil then
                inst:DoTaskInTime( 1 + math.random() * 1.2, function()
                    inst._vfx_fx_inst = SpawnPrefab(inst.vfx_fx)
                    inst._vfx_fx_inst.entity:AddFollower()
                    inst._vfx_fx_inst.entity:SetParent(inst.entity)
                    inst._vfx_fx_inst.Follower:FollowSymbol(inst.GUID, "siesta_canopy_shadow", -125, -75, 0)
                end)
            end
        end
    end
end
siestahut_clear_fn = function(inst)
    basic_clear_fn(inst, "siesta_canopy" )

    if inst._vfx_fx_inst ~= nil then
        inst._vfx_fx_inst:Remove()
        inst._vfx_fx_inst = nil
    end
end


--------------------------------------------------------------------------
--[[ bushhat skin functions ]]
--------------------------------------------------------------------------
local function bushhat_equipped(inst, data)
    if inst.vfx_fx ~= nil then
        if inst._vfx_fx_inst == nil then
            inst._vfx_fx_inst = SpawnPrefab(inst.vfx_fx)
            inst._vfx_fx_inst.entity:AddFollower()
            inst._vfx_fx_inst.entity:SetParent(data.owner.entity)
            inst._vfx_fx_inst.Follower:FollowSymbol(data.owner.GUID, "swap_hat", 0, -55, 0)
        end
    end
end

local function bushhat_unequipped(inst, owner)
    if inst._vfx_fx_inst ~= nil then
        inst._vfx_fx_inst:Remove()
        inst._vfx_fx_inst = nil
    end
end

function bushhat_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end

    basic_init_fn( inst, build_name, "hat_bush" )

    local skin_fx = SKIN_FX_PREFAB[build_name] --build_name is prefab name for bushhat
    if skin_fx ~= nil then
        inst.vfx_fx = skin_fx[1] ~= nil and skin_fx[1]:len() > 0 and skin_fx[1] or nil
        if inst.vfx_fx ~= nil then
            inst:ListenForEvent("equipped", bushhat_equipped)
            inst:ListenForEvent("unequipped", bushhat_unequipped)
            inst:ListenForEvent("onremove", bushhat_unequipped)
        end
    end
end
function bushhat_clear_fn(inst)
    basic_clear_fn(inst, "hat_bush" )

    inst:RemoveEventCallback("equipped", bushhat_equipped)
    inst:RemoveEventCallback("unequipped", bushhat_unequipped)
    inst:RemoveEventCallback("onremove", bushhat_unequipped)
end


--------------------------------------------------------------------------
--[[ Lureplant skin functions ]]
--------------------------------------------------------------------------

function lureplantbulb_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "eyeplant_bulb") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function lureplantbulb_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("eyeplant_bulb")
    inst.components.inventoryitem:ChangeImageName()
end

function lureplant_init_fn(inst, build_name)
    if inst.components.placer then
        inst.AnimState:SetSkin(build_name, "eyeplant_trap")
        return
    elseif not TheWorld.ismastersim then
        return
    end

    local skin_data = GetSkinData( build_name ) --build_name is skin name for yellowstaff
    inst.item_skinname = skin_data.granted_items[1]

    inst.AnimState:SetSkin(build_name, "eyeplant_trap")
    inst:SetSkin()
end

function lureplant_clear_fn(inst)
    inst.AnimState:SetBuild("eyeplant_trap")
    if not TheWorld.ismastersim then
        return
    end
    inst.item_skinname = nil
    inst:SetSkin()
end

--------------------------------------------------------------------------
--[[ Saddle basic skin functions ]]
--------------------------------------------------------------------------
saddle_basic_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "saddle_basic" )
    inst.components.saddler:SetSwaps( build_name, "swap_saddle", inst.GUID )
end
saddle_basic_clear_fn = function(inst)
    basic_clear_fn(inst, "saddle_basic" )
    inst.components.saddler:SetSwaps("saddle_basic", "swap_saddle")
end
saddle_race_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "saddle_race")
    inst.components.saddler:SetSwaps(build_name, "swap_saddle", inst.GUID)
end
saddle_race_clear_fn = function(inst)
    basic_clear_fn(inst, "saddle_race")
    inst.components.saddler:SetSwaps("saddle_race", "swap_saddle")
end
saddle_war_init_fn = function(inst, build_name)
    basic_init_fn(inst, build_name, "saddle_war")
    inst.components.saddler:SetSwaps(build_name, "swap_saddle", inst.GUID)
end
saddle_war_clear_fn = function(inst)
    basic_clear_fn(inst, "saddle_war")
    inst.components.saddler:SetSwaps("saddle_war", "swap_saddle")
end


--------------------------------------------------------------------------
--[[ Wigfrid helmet skin functions ]]
--------------------------------------------------------------------------
wathgrithrhat_init_fn = function(inst, build_name, opentop)
    basic_init_fn( inst, build_name, "hat_wathgrithr" )

    if opentop then
        inst:AddTag("open_top_hat")
    end
    
    if not TheWorld.ismastersim then
        return
    end
    
    AddSkinSounds(inst)
end
wathgrithrhat_clear_fn = function(inst)
    basic_clear_fn(inst, "hat_wathgrithr" )

    inst:RemoveTag("open_top_hat")

    RemoveSkinSounds(inst)
end
wathgrithr_improvedhat_init_fn = function(inst, build_name, opentop)
    basic_init_fn( inst, build_name, "hat_wathgrithr_improved" )

    if opentop then
        inst:AddTag("open_top_hat")
    end
    
    if not TheWorld.ismastersim then
        return
    end
    
    AddSkinSounds(inst)
end
wathgrithr_improvedhat_clear_fn = function(inst)
    basic_clear_fn(inst, "hat_wathgrithr_improved" )

    inst:RemoveTag("open_top_hat")

    RemoveSkinSounds(inst)
end


--------------------------------------------------------------------------
--[[ Pighouse skin functions ]]
--------------------------------------------------------------------------
pighouse_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "pig_house" )
    if inst._window ~= nil then
        inst._window.AnimState:SetSkin(build_name)
    end
    if inst._windowsnow ~= nil then
        inst._windowsnow.AnimState:SetSkin(build_name)
    end
end
pighouse_clear_fn = function(inst)
    basic_clear_fn(inst, "pig_house" )
    if inst._window ~= nil then
        inst._window.AnimState:SetBuild("pig_house")
    end
    if inst._windowsnow ~= nil then
        inst._windowsnow.AnimState:SetBuild("pig_house")
    end
end

--------------------------------------------------------------------------
--[[ Science machine skin functions ]]
--------------------------------------------------------------------------
researchlab_init_fn = function(inst, build_name)
    basic_init_fn( inst, build_name, "researchlab" )

    inst.AnimState:OverrideSymbol("bolt_b", "researchlab", "bolt_b")
    inst.AnimState:OverrideSymbol("bolt_c", "researchlab", "bolt_c")

    inst.AnimState:OverrideSymbol("rayFX", "researchlab", "rayFX")
    inst.AnimState:OverrideSymbol("glowFX", "researchlab", "glowFX")
    inst.AnimState:OverrideSymbol("sparkleFX", "researchlab", "sparkleFX")

    inst.AnimState:OverrideSymbol("shadow_plume", "researchlab", "shadow_plume")
    inst.AnimState:OverrideSymbol("shadow_wisp", "researchlab", "shadow_wisp")
end
researchlab_clear_fn = function(inst)
    basic_clear_fn(inst, "researchlab" )

    inst.AnimState:ClearOverrideSymbol("bolt_b")
    inst.AnimState:ClearOverrideSymbol("bolt_c")

    inst.AnimState:ClearOverrideSymbol("rayFX")
    inst.AnimState:ClearOverrideSymbol("glowFX")
    inst.AnimState:ClearOverrideSymbol("sparkleFX")

    inst.AnimState:ClearOverrideSymbol("shadow_plume")
    inst.AnimState:ClearOverrideSymbol("shadow_wisp")
end



--------------------------------------------------------------------------
--[[ Chester skin functions ]]
--------------------------------------------------------------------------
function chester_eyebone_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end
    inst:RefreshEye()
    inst:SetBuild()

    inst.linked_skinname = build_name--string.gsub(build_name, "chester_eyebone_", "chester_")
end
function chester_eyebone_clear_fn(inst)
    inst:RefreshEye()
    inst:SetBuild()

    inst.linked_skinname = nil
end

function chester_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end
    inst:SetBuild()
end
function chester_clear_fn(inst)
    inst:SetBuild()
end

--------------------------------------------------------------------------
--[[ Hutch skin functions ]]
--------------------------------------------------------------------------
function hutch_fishbowl_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end
    basic_init_fn( inst, build_name, "hutch_fishbowl" )
    inst:RefreshFishBowlIcon()

    inst.linked_skinname = build_name
end
function hutch_fishbowl_clear_fn(inst)
    basic_clear_fn(inst, "hutch_fishbowl" )
    inst:RefreshFishBowlIcon()

    inst.linked_skinname = nil
end

function hutch_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end
    inst:SetBuild()
end
function hutch_clear_fn(inst)
    inst:SetBuild()
end


--------------------------------------------------------------------------
--[[ Glommer skin functions ]]
--------------------------------------------------------------------------
function glommerflower_init_fn(inst, build_name)
    basic_init_fn( inst, build_name, "glommer_flower" )
    if not TheWorld.ismastersim then
        return
    end
    inst:RefreshFlowerIcon()
end
function glommerflower_clear_fn(inst)
    basic_clear_fn(inst, "glommer_flower" )
    inst:RefreshFlowerIcon()
end

glommer_init_fn = function(inst, build_name) basic_init_fn( inst, build_name, "glommer" ) end
glommer_clear_fn = function(inst) basic_clear_fn(inst, "glommer" ) end





--------------------------------------------------------------------------
--[[ Bundle skin functions ]]
--------------------------------------------------------------------------
function bundlewrap_init_fn(inst, build_name)
    basic_init_fn( inst, build_name, "bundle" )
    inst.components.bundlemaker:SetSkinData( build_name, inst.skin_id )
    
    if not TheWorld.ismastersim then
        return
    end

    AddSkinSounds(inst)
end
function bundlewrap_clear_fn(inst)
    basic_clear_fn(inst, "bundle" )
    inst.components.bundlemaker:SetSkinData()
 
    RemoveSkinSounds(inst)
end

function bundle_init_fn(inst, build_name)
    basic_init_fn( inst, build_name, "bundle" )
    inst:UpdateInventoryImage()

    AddSkinSounds(inst)
end
function bundle_clear_fn(inst)
    basic_clear_fn(inst, "bundle" )
    inst:UpdateInventoryImage()

    RemoveSkinSounds(inst)
end


--------------------------------------------------------------------------
--[[ Abigail skin functions ]]
--------------------------------------------------------------------------
function abigail_flower_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end
    inst.flower_skin_id:set(inst.skin_id)

    inst.AnimState:SetSkin(build_name, "abigail_flower_rework")
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
    inst.linked_skinname = string.gsub(build_name, "_flower", "")
end
function abigail_flower_clear_fn(inst)
    inst.AnimState:SetBuild("abigail_flower_rework")
    inst.linked_skinname = nil
    inst.components.inventoryitem:ChangeImageName()
end

function abigail_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end
    inst.AnimState:OverrideItemSkinSymbol("ghost_Hat", build_name, "ghost_Hat", inst.GUID, "ghost_abigail_build")
end
function abigail_clear_fn(inst)
    inst.AnimState:ClearOverrideSymbol("ghost_Hat")
end

--------------------------------------------------------------------------
--[[ Bug Net skin functions ]]
--------------------------------------------------------------------------
function bugnet_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end

    basic_init_fn( inst, build_name, "swap_bugnet" )

    AddSkinSounds(inst)
end
function bugnet_clear_fn(inst)
    basic_clear_fn(inst, "swap_bugnet" )

    RemoveSkinSounds(inst)
end

--------------------------------------------------------------------------
--[[ Crockpot skin functions ]]
--------------------------------------------------------------------------
function cookpot_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "cook_pot")
end
function cookpot_clear_fn(inst, build_name)
    inst.AnimState:SetBuild("cook_pot")
end


--------------------------------------------------------------------------
--[[ Firesuppressor skin functions ]]
--------------------------------------------------------------------------
function firesuppressor_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end

    if inst.prefab == "firesuppressor_placer" then
        for _, v in pairs(inst.components.placer.linked) do
            v.AnimState:SetSkin(build_name, "firefighter")
        end
    else
        inst.AnimState:SetSkin(build_name, "firefighter")
        if inst._fuellevel ~= nil then
            inst.AnimState:OverrideItemSkinSymbol("swap_meter", build_name, tostring(inst._fuellevel), inst.GUID, "firefighter_meter")
        else
            inst.AnimState:OverrideItemSkinSymbol("swap_meter", build_name, "10", inst.GUID, "firefighter_meter")
        end
    end
end
function firesuppressor_clear_fn(inst)
    inst.AnimState:SetBuild("firefighter")
    inst.AnimState:ClearOverrideSymbol("swap_meter")

    if inst._fuellevel ~= nil then
        inst.AnimState:OverrideSymbol("swap_meter", "firefighter_meter", tostring(inst._fuellevel))
    end
end

--------------------------------------------------------------------------
--[[ Firepit skin functions ]]
--------------------------------------------------------------------------
function firepit_init_fn(inst, build_name, fxoffset)
    if inst.components.placer ~= nil then
        --Placers can run this on clients as well as servers
        inst.AnimState:SetSkin(build_name, "firepit")
        return
    elseif not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, "firepit")
    inst.components.burnable:SetFXOffset(fxoffset)

    local skin_fx = SKIN_FX_PREFAB[build_name]
    if skin_fx ~= nil and skin_fx[1] ~= nil then
        inst._takefuel_fn = function(inst, data)
            local fuelvalue = data ~= nil and data.fuelvalue or 0
            if fuelvalue > 0 then
                local fx = SpawnPrefab(skin_fx[1])
                fx.entity:SetParent(inst.entity)
                fx.level:set(
                    (fuelvalue >= TUNING.LARGE_FUEL and 3) or
                    (fuelvalue >= TUNING.MED_FUEL and 2) or
                    1
                )
            end
        end
        inst:ListenForEvent("takefuel", inst._takefuel_fn)
    end

    if inst.restart_firepit ~= nil then
        inst:restart_firepit() --restart any fire after getting skinned to reposition
    end
end
function firepit_clear_fn(inst)
    inst.AnimState:SetBuild("firepit")
    inst.components.burnable.fxoffset = nil
    if inst._takefuel_fn ~= nil then
        inst:RemoveEventCallback("takefuel", inst._takefuel_fn )
        inst._takefuel_fn = nil
    end

    if inst.restart_firepit ~= nil then
        inst:restart_firepit() --restart any fire after getting cleared of a skin to reposition
    end
end

--------------------------------------------------------------------------
--[[ Campfire skin functions ]]
--------------------------------------------------------------------------
function campfire_init_fn(inst, build_name, fxoffset)
    if inst.components.placer ~= nil then
        --Placers can run this on clients as well as servers
        inst.AnimState:SetSkin(build_name, "campfire")
        return
    elseif not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, "campfire")
    local firefxdata = inst.components.burnable.fxdata[1]
    if firefxdata then
        if fxoffset then
            firefxdata.x = fxoffset.x
            firefxdata.y = fxoffset.y
            firefxdata.z = fxoffset.z
        else
            firefxdata.x = 0
            firefxdata.y = 0
            firefxdata.z = 0
        end
        inst.components.burnable:FixFX()
    end
end
function campfire_clear_fn(inst)
    inst.AnimState:SetBuild("campfire")
    local firefxdata = inst.components.burnable.fxdata[1]
    if firefxdata then
        firefxdata.x = 0
        firefxdata.y = 0
        firefxdata.z = 0
        inst.components.burnable:FixFX()
    end
end


--------------------------------------------------------------------------
--[[ Endothermic Firepit skin functions ]]
--------------------------------------------------------------------------
function coldfirepit_init_fn(inst, build_name, fxoffset)
    if inst.components.placer ~= nil then
        --Placers can run this on clients as well as servers
        inst.AnimState:SetSkin(build_name, "coldfirepit")
        return
    elseif not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, "coldfirepit")
    inst.components.burnable:SetFXOffset(fxoffset)

    if inst.restart_firepit ~= nil then
        inst:restart_firepit() --restart any fire after getting skinned to reposition
    end
end
function coldfirepit_clear_fn(inst)
    inst.AnimState:SetBuild("coldfirepit")
    inst.components.burnable.fxoffset = nil

    if inst.restart_firepit ~= nil then
        inst:restart_firepit() --restart any fire after getting cleared of a skin to reposition
    end
end


--------------------------------------------------------------------------
--[[ Pet skin functions ]]
--------------------------------------------------------------------------
function critter_builder_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
end

function pet_init_fn(inst, build_name, default_build)
    if not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, default_build)
end

function perdling_init_fn(inst, build_name, default_build, hungry_sound)
    if not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, default_build)
    inst.skin_hungry_sound = hungry_sound
end

function glomling_init_fn(inst, build_name, default_build)
    if not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, default_build)
    AddSkinSounds(inst)
end


function critter_dragonling_clear_fn(inst)
    inst.AnimState:SetBuild("dragonling_build")
end
function critter_dragonling_builder_clear_fn(inst)
    inst.linked_skinname = nil
end

function critter_glomling_clear_fn(inst)
    inst.AnimState:SetBuild("glomling_build")

    RemoveSkinSounds(inst)
end
function critter_glomling_builder_clear_fn(inst)
    inst.linked_skinname = nil
end

function critter_kitten_clear_fn(inst)
    inst.AnimState:SetBuild("kittington_build")
end
function critter_kitten_builder_clear_fn(inst)
    inst.linked_skinname = nil
end

function critter_lamb_clear_fn(inst)
    inst.AnimState:SetBuild("sheepington_build")
end
function critter_lamb_builder_clear_fn(inst)
    inst.linked_skinname = nil
end

function critter_perdling_clear_fn(inst)
    inst.AnimState:SetBuild("perdling_build")
    inst.skin_hungry_sound = nil
end
function critter_perdling_builder_clear_fn(inst)
    inst.linked_skinname = nil
end

function critter_puppy_clear_fn(inst)
    inst.AnimState:SetBuild("pupington_build")
end
function critter_puppy_builder_clear_fn(inst)
    inst.linked_skinname = nil
end

function critter_bulbin_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "bulbin_basic")
end
function critter_bulbin_clear_fn(inst)
    -- No default build fallback.
    inst.persists = false
    inst:DoStaticTaskInTime(0, inst.Remove)
end
function critter_bulbin_builder_clear_fn(inst)
    inst.linked_skinname = nil
end

function critter_eets_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "eets_basic")
end
function critter_eets_clear_fn(inst)
    -- No default build fallback.
    inst.persists = false
    inst:DoStaticTaskInTime(0, inst.Remove)
end
function critter_eets_builder_clear_fn(inst)
    inst.linked_skinname = nil
end

--------------------------------------------------------------------------
--[[ Mini Sign skin functions ]]
--------------------------------------------------------------------------
function minisign_item_init_fn(inst, build_name, anim_bank)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "sign_mini") --same hack is used here by the deployable code in player controller
    if anim_bank ~= nil then
        inst.AnimState:SetBank(anim_bank)
    end
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function minisign_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("sign_mini")
    inst.AnimState:SetBank("sign_mini")
    inst.components.inventoryitem:ChangeImageName()
end
function minisign_drawn_init_fn(inst, build_name, anim_bank)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "sign_mini") --same hack is used here by the deployable code in player controller
    if anim_bank ~= nil then
        inst.AnimState:SetBank(anim_bank)
    end
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function minisign_drawn_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("sign_mini")
    inst.AnimState:SetBank("sign_mini")
    inst.components.inventoryitem:ChangeImageName()
end
function minisign_init_fn(inst, build_name, anim_bank)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "sign_mini")
    if anim_bank ~= nil then
        inst.AnimState:SetBank(anim_bank)
    end
    inst.linked_skinname = build_name.."_item" --hack that relies on the build name to match the linked skinname, plus addition for the _item
    inst.linked_skinname_drawn = build_name.."_drawn" --hack that relies on the build name to match the linked skinname, plus addition for the _item
end
function minisign_clear_fn(inst)
    inst.linked_skinname = nil
    inst.linked_skinname_drawn = nil
    inst.AnimState:SetBuild("sign_mini")
    inst.AnimState:SetBank("sign_mini")
end

--------------------------------------------------------------------------
--[[ boat skin functions ]]
--------------------------------------------------------------------------
function boat_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "seafarer_boat") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function boat_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("seafarer_boat")
    inst.components.inventoryitem:ChangeImageName()
end
function boat_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "boat_test")
end
function boat_clear_fn(inst)
    inst.AnimState:SetBuild("boat_test")
end


--------------------------------------------------------------------------
--[[ Plank skin functions ]]
--------------------------------------------------------------------------
function walkingplank_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "boat_plank_build")
end
function walkingplank_clear_fn(inst, build_name)
    inst.AnimState:SetBuild("boat_plank_build")
end


--------------------------------------------------------------------------
--[[ steeringwheel skin functions ]]
--------------------------------------------------------------------------
function steeringwheel_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "seafarer_wheel") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function steeringwheel_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("seafarer_wheel")
    inst.components.inventoryitem:ChangeImageName()
end
function steeringwheel_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "boat_wheel")
end
function steeringwheel_clear_fn(inst)
    inst.AnimState:SetBuild("boat_wheel")
end


--------------------------------------------------------------------------
--[[ anchor skin functions ]]
--------------------------------------------------------------------------
function anchor_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "seafarer_anchor") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function anchor_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("seafarer_anchor")
    inst.components.inventoryitem:ChangeImageName()
end
function anchor_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "boat_anchor")
end
function anchor_clear_fn(inst)
    inst.AnimState:SetBuild("boat_anchor")
end

--------------------------------------------------------------------------
--[[ mastupgrade_lamp skin functions ]]
--------------------------------------------------------------------------
function mastupgrade_lamp_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "mastupgrade_lamp") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function mastupgrade_lamp_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("mastupgrade_lamp")
    inst.components.inventoryitem:ChangeImageName()
end
function mastupgrade_lamp_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "mastupgrade_lamp")
end
function mastupgrade_lamp_clear_fn(inst)
    inst.AnimState:SetBuild("mastupgrade_lamp")
end

--------------------------------------------------------------------------
--[[ mastupgrade_lightningrod skin functions ]]
--------------------------------------------------------------------------
function mastupgrade_lightningrod_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "mastupgrade_lightningrod") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function mastupgrade_lightningrod_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("mastupgrade_lightningrod")
    inst.components.inventoryitem:ChangeImageName()
end
function mastupgrade_lightningrod_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "mastupgrade_lightningrod")
end
function mastupgrade_lightningrod_clear_fn(inst)
    inst.AnimState:SetBuild("mastupgrade_lightningrod")
end
function mastupgrade_lightningrod_top_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "mastupgrade_lightningrod")
end
function mastupgrade_lightningrod_top_clear_fn(inst)
    inst.AnimState:SetBuild("mastupgrade_lightningrod")
end


--------------------------------------------------------------------------
--[[ wall_moonrock skin functions ]]
--------------------------------------------------------------------------
function wall_moonrock_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "wall_moonrock") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function wall_moonrock_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("wall_moonrock")
    inst.components.inventoryitem:ChangeImageName()
end
function wall_moonrock_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "wall_moonrock")
end
function wall_moonrock_clear_fn(inst)
    inst.AnimState:SetBuild("wall_moonrock")
end


--------------------------------------------------------------------------
--[[ wall_ruins skin functions ]]
--------------------------------------------------------------------------
function wall_ruins_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "wall_ruins") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function wall_ruins_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("wall_ruins")
    inst.components.inventoryitem:ChangeImageName()
end
function wall_ruins_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "wall_ruins")
end
function wall_ruins_clear_fn(inst)
    inst.AnimState:SetBuild("wall_ruins")
end

--------------------------------------------------------------------------
--[[ wall_stone skin functions ]]
--------------------------------------------------------------------------
function wall_stone_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "wall_stone") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function wall_stone_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("wall_stone")
    inst.components.inventoryitem:ChangeImageName()
end
function wall_stone_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "wall_stone")
end
function wall_stone_clear_fn(inst)
    inst.AnimState:SetBuild("wall_stone")
end

--------------------------------------------------------------------------
--[[ wall_dreadstone skin functions ]]
--------------------------------------------------------------------------
function wall_dreadstone_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "wall_dreadstone") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function wall_dreadstone_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("wall_dreadstone")
    inst.components.inventoryitem:ChangeImageName()
end
function wall_dreadstone_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "wall_dreadstone")
end
function wall_dreadstone_clear_fn(inst)
    inst.AnimState:SetBuild("wall_dreadstone")
end

--------------------------------------------------------------------------
--[[ wall_hay skin functions ]]
--------------------------------------------------------------------------
function wall_hay_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "wall_hay") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function wall_hay_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("wall_hay")
    inst.components.inventoryitem:ChangeImageName()
end
function wall_hay_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "wall_hay")
end
function wall_hay_clear_fn(inst)
    inst.AnimState:SetBuild("wall_hay")
end

--------------------------------------------------------------------------
--[[ wall_wood skin functions ]]
--------------------------------------------------------------------------
function wall_wood_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "wall_wood") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function wall_wood_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("wall_wood")
    inst.components.inventoryitem:ChangeImageName()
end
function wall_wood_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "wall_wood")
end
function wall_wood_clear_fn(inst)
    inst.AnimState:SetBuild("wall_wood")
end

--------------------------------------------------------------------------
--[[ Fence skin functions ]]
--------------------------------------------------------------------------
function fence_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "fence") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function fence_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("fence")
    inst.components.inventoryitem:ChangeImageName()
end
function fence_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "fence")
end
function fence_clear_fn(inst)
    inst.AnimState:SetBuild("fence")
end

--------------------------------------------------------------------------
--[[ Fence gate skin functions ]]
--------------------------------------------------------------------------
function fence_gate_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "fence_gate") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function fence_gate_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("fence_gate")
    inst.components.inventoryitem:ChangeImageName()
end
function fence_gate_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.dooranim.skin_id = inst.skin_id
    inst.dooranim.AnimState:SetSkin(build_name, "fence_gate")
end
function fence_gate_clear_fn(inst)
    inst.dooranim.skin_id = nil
    inst.dooranim.AnimState:SetBuild("fence_gate")
end

--------------------------------------------------------------------------
--[[ Mast skin functions ]]
--------------------------------------------------------------------------
function mast_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "seafarer_mast") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function mast_item_clear_fn(inst, build_name)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("seafarer_mast")
end
function mast_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "boat_mast2_wip")
end
function mast_clear_fn(inst, build_name)
    inst.AnimState:SetBuild("boat_mast2_wip")
end

--------------------------------------------------------------------------
--[[ record skin functions ]]
--------------------------------------------------------------------------
record_init_fn = function(inst, build_name, trackname)
    basic_init_fn(inst, build_name, "records")

    inst.record_displayname:set(build_name)
    if inst.components.inspectable then
        inst.components.inspectable:SetNameOverride(build_name)
    end

    if not TheWorld.ismastersim then
        return
    end

    if trackname then
        inst.songToPlay_skin = trackname
    end

    inst.linked_skinname = build_name
    AddSkinSounds(inst)
end
record_clear_fn = function(inst)
    basic_clear_fn(inst, inst.recorddata and inst.recorddata.build or "records")

    inst.record_displayname:set(inst.recorddata and inst.recorddata.displayname or "")
    if inst.components.inspectable then
        inst.components.inspectable:SetNameOverride(inst.recorddata and inst.recorddata.displayname or nil)
    end
    if inst.components.inventoryitem then
        inst.components.inventoryitem:ChangeImageName(inst.recorddata and inst.recorddata.imageicon or nil)
    end

    inst.songToPlay_skin = nil

    inst.linked_skinname = nil
    RemoveSkinSounds(inst)
end

--------------------------------------------------------------------------
--[[ Mast Malbatross skin functions ]] 
--------------------------------------------------------------------------
function mast_malbatross_item_init_fn(inst, build_name)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "seafarer_mast_malbatross") --same hack is used here by the deployable code in player controller
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function mast_malbatross_item_clear_fn(inst, build_name)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("seafarer_mast_malbatross")
end
function mast_malbatross_init_fn(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "boat_mast_malbatross_build")
end
function mast_malbatross_clear_fn(inst, build_name)
    inst.AnimState:SetBuild("boat_mast_malbatross_build")
end


--------------------------------------------------------------------------
--[[ Bernie skin functions ]]
--------------------------------------------------------------------------
function bernie_inactive_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "bernie_build")
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function bernie_inactive_clear_fn(inst)
    inst.AnimState:SetBuild("bernie_build")
    inst.components.inventoryitem:ChangeImageName()
end

function bernie_active_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "bernie_build")
end
function bernie_active_clear_fn(inst)
    inst.AnimState:SetBuild("bernie_build")
end

function bernie_big_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "bernie_build")
    if inst.SetBernieSkinBuild ~= nil then
        inst:SetBernieSkinBuild(build_name)
    else
        inst.AnimState:SetBuild("bernie_build")
    end
end
function bernie_big_clear_fn(inst)
    if inst.ClearBernieSkinBuild ~= nil then
        inst:ClearBernieSkinBuild()
    else
        inst.AnimState:SetBuild("bernie_build")
    end
end

--------------------------------------------------------------------------
--[[ ResearchLab4 skin functions ]]
--------------------------------------------------------------------------
function researchlab4_init_fn(inst, build_name)
    if inst.components.placer ~= nil then
        --Placers can run this on clients as well as servers
        inst.AnimState:OverrideItemSkinSymbol("machine_hat", build_name, "machine_hat", inst.GUID, "researchlab4")
        return
    elseif not TheWorld.ismastersim then
        return
    end

    inst.AnimState:OverrideItemSkinSymbol("machine_hat", build_name, "machine_hat", inst.GUID, "researchlab4")
end
function researchlab4_clear_fn(inst)
    inst.AnimState:ClearOverrideSymbol("machine_hat")
end


--------------------------------------------------------------------------
--[[ Reviver skin functions ]]
--------------------------------------------------------------------------
local function reviver_playbeatanimation(inst)
    inst.AnimState:PlayAnimation("idle")
    inst.highlightchildren[1].AnimState:PlayAnimation("idle")
end

function reviver_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, "bloodpump")
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())

    local skin_fx = SKIN_FX_PREFAB[build_name]
    if skin_fx ~= nil then
        inst.reviver_beat_fx = skin_fx[1] ~= "" and skin_fx[1] or nil

        if skin_fx[2] ~= nil then
            local fx = SpawnPrefab(skin_fx[2])
            fx.entity:SetParent(inst.entity)
            fx.AnimState:OverrideItemSkinSymbol("bloodpump01", build_name, "bloodpumpglow", inst.GUID, "bloodpump")
            inst.highlightchildren = { fx }
            inst.PlayBeatAnimation = reviver_playbeatanimation
        end
    end

    AddSkinSounds(inst)

    inst:skin_switched()
end
function reviver_clear_fn(inst)
    inst.AnimState:SetBuild("bloodpump")
    inst.components.inventoryitem:ChangeImageName()

    inst.reviver_beat_fx = nil
    for _,v in pairs( inst.highlightchildren ) do
        v:Remove()
    end
    inst.PlayBeatAnimation = inst.DefaultPlayBeatAnimation
    inst.highlightchildren = nil

    RemoveSkinSounds(inst)

    inst:skin_switched()
end

--------------------------------------------------------------------------
--[[ Cane skin functions ]]
--------------------------------------------------------------------------
local TRAIL_FLAGS = { "shadowtrail", "canetrail" }
local function cane_do_trail(inst)
    local owner = inst.components.inventoryitem:GetGrandOwner() or inst
    if not owner.entity:IsVisible() then
        return
    end

    local x, y, z = owner.Transform:GetWorldPosition()
    if owner.sg ~= nil and owner.sg:HasStateTag("moving") then
        local theta = -owner.Transform:GetRotation() * DEGREES
        local speed = owner.components.locomotor:GetRunSpeed() * .1
        x = x + speed * math.cos(theta)
        z = z + speed * math.sin(theta)
    end
    local mounted = owner.components.rider ~= nil and owner.components.rider:IsRiding()
    local map = TheWorld.Map
    local offset = FindValidPositionByFan(
        math.random() * TWOPI,
        (mounted and 1 or .5) + math.random() * .5, -- NOTES(JBK): Keep in sync with cane vfx radius checks. [CSTRC]
        4,
        function(offset)
            local pt = Vector3(x + offset.x, 0, z + offset.z)
            return map:IsPassableAtPoint(pt:Get())
                and not map:IsPointNearHole(pt)
                and #TheSim:FindEntities(pt.x, 0, pt.z, .7, nil, nil, TRAIL_FLAGS) <= 0
        end
    )

    if offset ~= nil then
        local fx = SpawnPrefab(inst.trail_fx)
        fx.Transform:SetPosition(x + offset.x, 0, z + offset.z)
        if fx.SetOwnerAffinity then
            local skilltreeowner = owner
            if skilltreeowner.prefab == "wx78_backupbody_inventory" then
                -- Hack to move the reference to the backupbody.
                local parent = skilltreeowner.entity:GetParent()
                if parent and parent.prefab == "wx78_backupbody" then
                    skilltreeowner = parent
                end
            end
            if skilltreeowner.wx78_classified then
                skilltreeowner = skilltreeowner.wx78_classified:GetOwningPlayer() or skilltreeowner
            end
            if skilltreeowner.components.skilltreeupdater then
                if skilltreeowner.components.skilltreeupdater:HasSkillTag("lunar_favor") then
                    fx:SetOwnerAffinity("LUNAR")
                elseif skilltreeowner.components.skilltreeupdater:HasSkillTag("shadow_favor") then
                    fx:SetOwnerAffinity("SHADOW")
                end
            end
        end
        if fx.TrackOwnerAndCane then
            fx:TrackOwnerAndCane(owner, inst)
        end
    end
end

local function cane_equipped(inst, data)
    if inst.vfx_fx ~= nil then
        if inst._vfx_fx_inst == nil then
            inst._vfx_fx_inst = SpawnPrefab(inst.vfx_fx)
            inst._vfx_fx_inst.entity:AddFollower()
        end
        inst._vfx_fx_inst.entity:SetParent(data.owner.entity)
        inst._vfx_fx_inst.Follower:FollowSymbol(data.owner.GUID, "swap_object", 0, inst.vfx_fx_offset or 0, 0)
    end
    if inst.trail_fx ~= nil and inst._trailtask == nil then
        inst._trailtask = inst:DoPeriodicTask(6 * FRAMES, cane_do_trail, 2 * FRAMES)
    end
end

local function cane_unequipped(inst, owner)
    if inst._vfx_fx_inst ~= nil then
        inst._vfx_fx_inst:Remove()
        inst._vfx_fx_inst = nil
    end
    if inst._trailtask ~= nil then
        inst._trailtask:Cancel()
        inst._trailtask = nil
    end
end

function cane_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end

    basic_init_fn( inst, build_name, "swap_cane" )
    inst.AnimState:OverrideSymbol("grass", "swap_cane", "grass")

    local skin_fx = SKIN_FX_PREFAB[build_name] --build_name is prefab name for canes
    if skin_fx ~= nil then
        inst.vfx_fx = skin_fx[1] ~= nil and skin_fx[1]:len() > 0 and skin_fx[1] or nil
        inst.trail_fx = skin_fx[2]
        if inst.vfx_fx ~= nil or inst.trail_fx ~= nil then
            inst:ListenForEvent("equipped", cane_equipped)
            inst:ListenForEvent("unequipped", cane_unequipped)
            if inst.vfx_fx ~= nil then
                inst.vfx_fx_offset = -105
                inst:ListenForEvent("onremove", cane_unequipped)
            end
        end
    end
end
function cane_clear_fn(inst)
    basic_clear_fn(inst, "swap_cane" )
    inst.AnimState:ClearOverrideSymbol("grass")

    inst:RemoveEventCallback("equipped", cane_equipped)
    inst:RemoveEventCallback("unequipped", cane_unequipped)
    inst:RemoveEventCallback("onremove", cane_unequipped)
end


local function nightsword_equipped(inst, data)
    if inst.vfx_fx ~= nil then
        if inst._vfx_fx_inst == nil then
            inst._vfx_fx_inst = SpawnPrefab(inst.vfx_fx)
            inst._vfx_fx_inst.entity:AddFollower()
        end
        inst._vfx_fx_inst.entity:SetParent(data.owner.entity)
        inst._vfx_fx_inst.Follower:FollowSymbol(data.owner.GUID, "swap_object", 0, -100, 0)
    end
end

local function nightsword_unequipped(inst, owner)
    if inst._vfx_fx_inst ~= nil then
        inst._vfx_fx_inst:Remove()
        inst._vfx_fx_inst = nil
    end
end

function nightsword_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end

    basic_init_fn( inst, build_name, "nightmaresword" )

    local skin_fx = SKIN_FX_PREFAB[build_name] --build_name is prefab name for nightsword
    if skin_fx ~= nil then
        inst.vfx_fx = skin_fx[1] ~= nil and skin_fx[1]:len() > 0 and skin_fx[1] or nil
        if inst.vfx_fx ~= nil then
            inst:ListenForEvent("equipped", nightsword_equipped)
            inst:ListenForEvent("unequipped", nightsword_unequipped)
            inst:ListenForEvent("onremove", nightsword_unequipped)
        end
    end
end
function nightsword_clear_fn(inst)
    basic_clear_fn(inst, "nightmaresword" )

    inst:RemoveEventCallback("equipped", nightsword_equipped)
    inst:RemoveEventCallback("unequipped", nightsword_unequipped)
    inst:RemoveEventCallback("onremove", nightsword_unequipped)
end

function glasscutter_init_fn(inst, build_name)
    basic_init_fn( inst, build_name, "glasscutter" )

    if not TheWorld.ismastersim then
        return
    end

    AddSkinSounds(inst)
end
function glasscutter_clear_fn(inst)
    basic_clear_fn(inst, "glasscutter" )

    RemoveSkinSounds(inst)
end
--------------------------------------------------------------------------
--[[ Staff skin functions ]]
--------------------------------------------------------------------------
local function staff_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end

    basic_init_fn( inst, build_name, "staffs" )
    inst.AnimState:OverrideSymbol("grass", "staffs", "grass")

    AddSkinSounds(inst)
end
local function staff_clear_fn(inst)
    basic_clear_fn(inst, "staffs" )
    inst.AnimState:ClearOverrideSymbol("grass")

    RemoveSkinSounds(inst)
end

local function caststaff_init_fn(inst, build_name)
    staff_init_fn(inst, build_name)

    AddSkinSounds(inst)
end
local function caststaff_clear_fn(inst)
    staff_clear_fn(inst)

    RemoveSkinSounds(inst)
end

function orangestaff_init_fn(inst, build_name)
    staff_init_fn(inst, build_name)

    if not TheWorld.ismastersim then
        return
    end

    local skin_fx = SKIN_FX_PREFAB[build_name] --build_name is prefab name for orangestaff
    if skin_fx ~= nil then
        inst.vfx_fx = skin_fx[1] ~= nil and skin_fx[1]:len() > 0 and skin_fx[1] or nil
        inst.trail_fx = skin_fx[2] ~= nil and skin_fx[2]:len() > 0 and skin_fx[2] or nil
        if inst.vfx_fx ~= nil or inst.trail_fx ~= nil then
            inst:ListenForEvent("equipped", cane_equipped)
            inst:ListenForEvent("unequipped", cane_unequipped)
            if inst.vfx_fx ~= nil then
                inst.vfx_fx_offset = -120
                inst:ListenForEvent("onremove", cane_unequipped)
            end
        end

        if skin_fx[3] ~= nil then
            inst.components.blinkstaff:SetFX(skin_fx[3], skin_fx[4])
        end
    end
end
function orangestaff_clear_fn(inst)
    staff_clear_fn(inst)

    inst:RemoveEventCallback("equipped", cane_equipped)
    inst:RemoveEventCallback("unequipped", cane_unequipped)
    inst:RemoveEventCallback("onremove", cane_unequipped)

    inst.components.blinkstaff:SetFX("sand_puff_large_front", "sand_puff_large_back")
    inst.components.blinkstaff:ResetSoundFX()
end

function yellowstaff_init_fn(inst, build_name)
    caststaff_init_fn(inst, build_name)

    local skin_data = GetSkinData( build_name ) --build_name is skin name for yellowstaff
    inst.morph_skin = skin_data.granted_items[1]
end
function yellowstaff_clear_fn(inst)
    caststaff_clear_fn(inst)
    inst.morph_skin = nil
end

opalstaff_init_fn = caststaff_init_fn
opalstaff_clear_fn = caststaff_clear_fn
firestaff_init_fn = staff_init_fn
firestaff_clear_fn = staff_clear_fn
icestaff_init_fn = staff_init_fn
icestaff_clear_fn = staff_clear_fn
greenstaff_init_fn = staff_init_fn
greenstaff_clear_fn = staff_clear_fn
telestaff_init_fn = caststaff_init_fn
telestaff_clear_fn = caststaff_clear_fn

--------------------------------------------------------------------------
--[[ Thermal Stone skin functions ]]
--------------------------------------------------------------------------
function heatrock_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, "heat_rock")
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName()..tostring(inst.currentTempRange))
end
function heatrock_clear_fn(inst)
    inst.AnimState:SetBuild("heat_rock")
    inst.components.inventoryitem:ChangeImageName("heat_rock"..tostring(inst.currentTempRange))
end


--------------------------------------------------------------------------
--[[ Lantern skin functions ]]
--------------------------------------------------------------------------
local function lantern_onremovefx(fx)
    fx._lantern._lit_fx_inst = nil
end

local function lantern_enterlimbo(inst)
    --V2C: wow! superhacks!
    --     we want to drop the FX behind when the item is picked up, but the transform
    --     is cleared before lantern_off is reached, so we need to figure out where we
    --     were just before.
    if inst._lit_fx_inst ~= nil then
        inst._lit_fx_inst._lastpos = inst._lit_fx_inst:GetPosition()
        local parent = inst.entity:GetParent()
        if parent ~= nil then
            local x, y, z = parent.Transform:GetWorldPosition()
            local angle = (360 - parent.Transform:GetRotation()) * DEGREES
            local dx = inst._lit_fx_inst._lastpos.x - x
            local dz = inst._lit_fx_inst._lastpos.z - z
            local sinangle, cosangle = math.sin(angle), math.cos(angle)
            inst._lit_fx_inst._lastpos.x = dx * cosangle + dz * sinangle
            inst._lit_fx_inst._lastpos.y = inst._lit_fx_inst._lastpos.y - y
            inst._lit_fx_inst._lastpos.z = dz * cosangle - dx * sinangle
        end
    end
end

local function lantern_off(inst)
    local fx = inst._lit_fx_inst
    if fx ~= nil then
        if fx.KillFX ~= nil then
            inst._lit_fx_inst = nil
            inst:RemoveEventCallback("onremove", lantern_onremovefx, fx)
            fx:RemoveEventCallback("enterlimbo", lantern_enterlimbo, inst)
            fx._lastpos = fx._lastpos or fx:GetPosition()
            fx.entity:SetParent(nil)
            if fx.Follower ~= nil then
                fx.Follower:StopFollowing()
            end
            fx.Transform:SetPosition(fx._lastpos:Get())
            fx:KillFX()
        else
            fx:Remove()
        end
    end
end

local function lantern_on(inst)
    local owner = inst.components.inventoryitem.owner
    if owner ~= nil then
        if inst._lit_fx_inst ~= nil and inst._lit_fx_inst.prefab ~= inst._heldfx then
            lantern_off(inst)
        end
        if inst._heldfx ~= nil then
            if inst._lit_fx_inst == nil then
                inst._lit_fx_inst = SpawnPrefab(inst._heldfx)
                inst._lit_fx_inst._lantern = inst
                if inst._overridesymbols ~= nil and inst._lit_fx_inst.AnimState ~= nil then
                    for i, v in ipairs(inst._overridesymbols) do
                        inst._lit_fx_inst.AnimState:OverrideItemSkinSymbol(v, inst:GetSkinBuild(), v, inst.GUID, "lantern")
                    end
                end
                inst._lit_fx_inst.entity:AddFollower()
                inst:ListenForEvent("onremove", lantern_onremovefx, inst._lit_fx_inst)
            end
            inst._lit_fx_inst.entity:SetParent(owner.entity)
            inst._lit_fx_inst.Follower:FollowSymbol(owner.GUID, "swap_object", inst._followoffset ~= nil and inst._followoffset.x or 0, inst._followoffset ~= nil and inst._followoffset.y or 0, inst._followoffset ~= nil and inst._followoffset.z or 0)
        end
    else
        if inst._lit_fx_inst ~= nil and inst._lit_fx_inst.prefab ~= inst._groundfx then
            lantern_off(inst)
        end
        if inst._groundfx ~= nil then
            if inst._lit_fx_inst == nil then
                inst._lit_fx_inst = SpawnPrefab(inst._groundfx)
                inst._lit_fx_inst._lantern = inst
                if inst._overridesymbols ~= nil and inst._lit_fx_inst.AnimState ~= nil then
                    for i, v in ipairs(inst._overridesymbols) do
                        inst._lit_fx_inst.AnimState:OverrideItemSkinSymbol(v, inst:GetSkinBuild(), v, inst.GUID, "lantern")
                    end
                end
                inst:ListenForEvent("onremove", lantern_onremovefx, inst._lit_fx_inst)
                if inst._lit_fx_inst.KillFX ~= nil then
                    inst._lit_fx_inst:ListenForEvent("enterlimbo", lantern_enterlimbo, inst)
                end
            end
            inst._lit_fx_inst.entity:SetParent(inst.entity)
        end
    end
end

function lantern_init_fn(inst, build_name, overridesymbols, followoffset)
    if not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, "lantern")

    local skin_fx = SKIN_FX_PREFAB[build_name] --build_name is prefab name for lanterns
    if skin_fx ~= nil then
        inst._heldfx = skin_fx[1]
        inst._groundfx = skin_fx[2]
        if inst._heldfx ~= nil or inst._groundfx ~= nil then
            inst._overridesymbols = overridesymbols
            inst._followoffset = followoffset
            inst:ListenForEvent("lantern_on", lantern_on)
            inst:ListenForEvent("lantern_off", lantern_off)
            inst:ListenForEvent("unequipped", lantern_off)
            inst:ListenForEvent("onremove", lantern_off)
        end
    end

    if inst.components.machine.ison then
        lantern_on(inst)
    end
end

function lantern_clear_fn(inst)
    inst.AnimState:SetBuild("lantern")

    lantern_off(inst)

    inst._heldfx = nil
    inst._groundfx = nil
    inst._overridesymbols = nil
    inst._followoffset = nil

    inst:RemoveEventCallback("lantern_on", lantern_on)
    inst:RemoveEventCallback("lantern_off", lantern_off)
    inst:RemoveEventCallback("unequipped", lantern_off)
    inst:RemoveEventCallback("onremove", lantern_off)
end

--------------------------------------------------------------------------
--[[ Pan flute skin functions ]]
--------------------------------------------------------------------------
panflute_init_fn = function(inst, build_name)
    if inst.components.placer == nil and not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, "pan_flute")
    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
    end

end
panflute_clear_fn = function(inst)    
    inst.AnimState:SetBuild("pan_flute")
    if inst.components.inventoryitem ~= nil then
        inst.components.inventoryitem:ChangeImageName()
    end
end


--------------------------------------------------------------------------
--[[ ResearchLab2 skin functions ]]
--------------------------------------------------------------------------
local function researchlab2_cancelflash(inst)
    if inst.flashtasks then
        for i = 1, #inst.flashtasks do
            table.remove(inst.flashtasks):Cancel()
        end
    end
end

local function researchlab2_applyflash(inst, intensity)
    inst.AnimState:SetLightOverride(intensity * .6)
    if inst.highlightchildren ~= nil then
        inst.highlightchildren[1].AnimState:SetLightOverride(intensity)
    end
end

local function researchlab2_flashupdate(inst, intensity, totalframes)
    inst.flashframe = inst.flashframe + 1
    if inst.flashframe < totalframes then
        local k = inst.flashframe / totalframes
        researchlab2_applyflash(inst, (1 - k * k) * intensity)
    else
        inst.flashfadetask:Cancel()
        inst.flashfadetask = nil
        inst.flashframe = nil
        researchlab2_applyflash(inst, 0)
    end
end

local function researchlab2_flash(inst, intensity, frames)
    if not inst.AnimState:IsCurrentAnimation("proximity_loop") and not inst.AnimState:IsCurrentAnimation("proximity_gift_loop") then
        researchlab2_cancelflash(inst)
        return
    end
    if inst.flashfadetask ~= nil then
        inst.flashfadetask:Cancel()
    end
    inst.flashfadetask = inst:DoPeriodicTask(0, researchlab2_flashupdate, nil, intensity, frames)
    inst.flashframe = -1
    researchlab2_applyflash(inst, intensity * .5)
end

local function researchlab2_checkflashing(inst, anim)
    if inst.checkanimtask ~= nil then
        inst.checkanimtask:Cancel()
        inst.checkanimtask = nil
    end
    researchlab2_cancelflash(inst)
    if anim == "proximity_loop" or anim == "proximity_gift_loop" then
        local period = 49 * FRAMES
        table.insert(inst.flashtasks, inst:DoPeriodicTask(period, researchlab2_flash, 18 * FRAMES, .2, 8))
        table.insert(inst.flashtasks, inst:DoPeriodicTask(period, researchlab2_flash, 24 * FRAMES, .2, 10))
    end
end

local function researchlab2_checkanim(inst)
    if inst.AnimState:IsCurrentAnimation("proximity_loop") or inst.AnimState:IsCurrentAnimation("proximity_gift_loop") then
        inst.checkanimtask = nil
        researchlab2_checkflashing(inst, "proximity_loop")
    else
        inst.checkanimtask = inst:DoTaskInTime(inst.AnimState:GetCurrentAnimationLength() - inst.AnimState:GetCurrentAnimationTime() + FRAMES, researchlab2_checkanim)
    end
end

local function researchlab2_playanimation(inst, anim, loop)
    inst.AnimState:PlayAnimation(anim, loop)
    inst.highlightchildren[1].AnimState:PlayAnimation(anim, loop)
    researchlab2_checkflashing(inst, anim)
end

local function researchlab2_pushanimation(inst, anim, loop)
    local wasplaying = inst.AnimState:IsCurrentAnimation(anim)
    inst.AnimState:PushAnimation(anim, loop)
    if inst.highlightchildren then
        inst.highlightchildren[1].AnimState:PushAnimation(anim, loop)
    end
    if not wasplaying and inst.AnimState:IsCurrentAnimation(anim) then
        researchlab2_checkflashing(inst, anim)
    elseif (anim == "proximity_gift_loop" or anim == "proximity_loop") and inst.checkanimtask == nil then
        inst.checkanimtask = inst:DoTaskInTime(inst.AnimState:GetCurrentAnimationLength() - inst.AnimState:GetCurrentAnimationTime() + FRAMES, researchlab2_checkanim)
    end
end

function researchlab2_init_fn(inst, build_name)
    if inst.components.placer ~= nil then
        --Placers can run this on clients as well as servers
        inst.AnimState:SetSkin(build_name, "researchlab2")
        return
    elseif not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, "researchlab2")
    inst.AnimState:OverrideSymbol("shadow_plume", "researchlab2", "shadow_plume")
    inst.AnimState:OverrideSymbol("shadow_wisp", "researchlab2", "shadow_wisp")

    local skin_fx = SKIN_FX_PREFAB[build_name]
    if skin_fx ~= nil and skin_fx[1] ~= nil then
        local fx = SpawnPrefab(skin_fx[1])
        fx.entity:SetParent(inst.entity)
        for i = 1, 4 do
            local symbol = "newfx"..tostring(i)
            fx.AnimState:OverrideItemSkinSymbol(symbol, build_name, symbol, inst.GUID, "researchlab2")
        end
        inst.highlightchildren = { fx }
        inst.flashtasks = {}
        inst._PlayAnimation = researchlab2_playanimation
        inst._PushAnimation = researchlab2_pushanimation

        if inst.AnimState:IsCurrentAnimation("proximity_loop") then
            researchlab2_playanimation(inst, "proximity_loop", true)
        end
        if inst.AnimState:IsCurrentAnimation("proximity_gift_loop") then
            researchlab2_playanimation(inst, "proximity_gift_loop", true)
        end
    end
end
function researchlab2_clear_fn(inst)
    inst.AnimState:SetBuild("researchlab2")
    inst.AnimState:ClearOverrideSymbol("shadow_plume")
    inst.AnimState:ClearOverrideSymbol("shadow_wisp")

    if inst.highlightchildren then
        for _,v in pairs( inst.highlightchildren ) do
            v:Remove()
        end
    end
    researchlab2_cancelflash(inst)
    inst.flashtasks = nil
    inst._PlayAnimation = Default_PlayAnimation
    inst._PushAnimation = Default_PushAnimation
    inst.highlightchildren = nil
end

--------------------------------------------------------------------------
--[[ Icebox skin functions ]]
--------------------------------------------------------------------------
local function icebox_opened(inst)
    local x, y, z = inst.Transform:GetWorldPosition()
    if inst.open_fx ~= nil then
        local t = GetTime()
        if t >= (inst._open_fx_time or 0) then
            inst._open_fx_time = t + 1.3
            SpawnPrefab(inst.open_fx).Transform:SetPosition(x, y, z)
        end
    end
    if inst.frost_fx ~= nil and inst._frostfx == nil then
        inst._frostfx = SpawnPrefab(inst.frost_fx)
        inst._frostfx.Transform:SetPosition(x, y, z)

        --Note(Peter) Set the skin build here instead of overriding specific symbols, but we'd need to assign the id/sig first
        inst._frostfx.AnimState:OverrideItemSkinSymbol("cold_air", inst:GetSkinName(), "cold_air", inst.GUID, "ice_box")
        inst._frostfx.AnimState:OverrideItemSkinSymbol("blink_dot", inst:GetSkinName(), "blink_dot", inst.GUID, "ice_box")
    end
end

local function icebox_closed(inst)
    if inst._frostfx ~= nil then
        inst._frostfx:Kill()
        inst._frostfx = nil
    end
end

function icebox_init_fn(inst, build_name)
    if inst.components.placer ~= nil then
        --Placers can run this on clients as well as servers
        inst.AnimState:SetSkin(build_name, "ice_box")
        return
    elseif not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, "ice_box")

    local skin_fx = SKIN_FX_PREFAB[build_name]
    if skin_fx ~= nil then
        inst.frost_fx = skin_fx[1] ~= nil and skin_fx[1]:len() > 0 and skin_fx[1] or nil
        inst.open_fx = skin_fx[2]
        if inst.frost_fx ~= nil or inst.open_fx ~= nil then
            inst:ListenForEvent("onopen", icebox_opened)
            if inst.frost_fx ~= nil then
                inst:ListenForEvent("onclose", icebox_closed)
                inst:ListenForEvent("onremove", icebox_closed)
            end
        end
    end

    if inst.AnimState:IsCurrentAnimation("open") then
        icebox_opened(inst)
    end
end
function icebox_clear_fn(inst)
    inst.AnimState:SetBuild("ice_box")

    inst:RemoveEventCallback("onopen", icebox_opened)
    inst:RemoveEventCallback("onclose", icebox_closed)
    inst:RemoveEventCallback("onremove", icebox_closed)

    icebox_closed(inst)
end

--------------------------------------------------------------------------
--[[ Tele focus skin functions ]]
--------------------------------------------------------------------------
function telebase_init_fn(inst, build_name)
    if inst.components.placer ~= nil then
        --Placers can run this on clients as well as servers
        inst.AnimState:SetSkin(build_name, "staff_purple_base_ground")

        for _,decor in pairs(inst.components.placer.linked ) do
            decor.AnimState:SetSkin(build_name, "staff_purple_base_ground")
        end
        return
    elseif not TheWorld.ismastersim then
        return
    end

    inst.AnimState:SetSkin(build_name, "staff_purple_base_ground")

    inst.linked_skinname = string.gsub(build_name, "telebase", "gemsocket")
end
function telebase_clear_fn(inst)
    inst.AnimState:SetBuild("staff_purple_base_ground")
    inst.linked_skinname = nil
end

function gemsocket_init_fn(inst, build_name)
    if not TheWorld.ismastersim then
        return
    end
    inst.AnimState:SetSkin(build_name, "staff_purple_base")
end
function gemsocket_clear_fn(inst)
    inst.AnimState:SetBuild("staff_purple_base")
end

-- Unsorted.

function molehat_init_fn(inst, build_name, opentop)
    basic_init_fn(inst, build_name, "hat_mole")
    if opentop then
        inst:AddTag("open_top_hat")
        inst.components.equippable:SetOnEquip(inst._skinfns.opentop_onequip)
    end
end
function molehat_clear_fn(inst)
    basic_clear_fn(inst, "hat_mole")
    inst:RemoveTag("open_top_hat")
    inst.components.equippable:SetOnEquip(inst._skinfns.simple_onequip)
end

function premiumwateringcan_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "premiumwateringcan")
end
function premiumwateringcan_clear_fn(inst)
    basic_clear_fn(inst, "premiumwateringcan")
end

function mushroom_farm_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "mushroom_farm")
end
function mushroom_farm_clear_fn(inst)
    basic_clear_fn(inst, "mushroom_farm")
end

function dock_woodposts_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "dock_woodposts")
    inst.AnimState:PlayAnimation("idle" .. (inst._post_id or tostring(math.random(1, 3))))
end
function dock_woodposts_clear_fn(inst)
    basic_clear_fn(inst, "dock_woodposts")
    inst.AnimState:PlayAnimation("idle" .. (inst._post_id or tostring(math.random(1, 3))))
end

function dock_woodposts_item_init_fn(inst, build_name, anim_bank)
    inst.linked_skinname = build_name --hack that relies on the build name to match the linked skinname
    inst.AnimState:SetSkin(build_name, "dock_woodposts") --same hack is used here by the deployable code in player controller
    if anim_bank ~= nil then
        inst.AnimState:SetBank(anim_bank)
    end
    inst.components.inventoryitem:ChangeImageName(inst:GetSkinName())
end
function dock_woodposts_item_clear_fn(inst)
    inst.linked_skinname = nil
    inst.AnimState:SetBuild("dock_woodposts")
    inst.AnimState:SetBank("dock_woodposts")
    inst.components.inventoryitem:ChangeImageName()
end


function trophyscale_fish_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "scale_o_matic")
end
function trophyscale_fish_clear_fn(inst)
    basic_clear_fn(inst, "scale_o_matic")
end

function trophyscale_oversizedveggies_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "trophyscale_oversizedveggies")
end
function trophyscale_oversizedveggies_clear_fn(inst)
    basic_clear_fn(inst, "trophyscale_oversizedveggies")
end

function resurrectionstatue_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "wilsonstatue")
end
function resurrectionstatue_clear_fn(inst)
    basic_clear_fn(inst, "wilsonstatue")
end

function antlionhat_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "hat_antlion")
end
function antlionhat_clear_fn(inst)
    basic_clear_fn(inst, "hat_antlion")
end
function woodcarvedhat_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "hat_woodcarved")
end
function woodcarvedhat_clear_fn(inst)
    basic_clear_fn(inst, "hat_woodcarved")
end
function nightstick_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "nightstick")
end
function nightstick_clear_fn(inst)
    basic_clear_fn(inst, "nightstick")
end
function hawaiianshirt_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "torso_hawaiian")
end
function hawaiianshirt_clear_fn(inst)
    basic_clear_fn(inst, "torso_hawaiian")
end
function icehat_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "hat_ice")
end
function icehat_clear_fn(inst)
    basic_clear_fn(inst, "hat_ice")
end
function w_radio_init_fn(inst, build_name, skin_custom)
    basic_init_fn(inst, build_name, "w_radio")
    if inst.OnWRadioSkinChanged then
    	inst:OnWRadioSkinChanged(build_name, skin_custom)
    end
end
function w_radio_clear_fn(inst)
	--basic_clear_fn(inst, "w_radio") --there isn't actually a default build
	if inst.OnWRadioSkinChanged then
		inst:OnWRadioSkinChanged(nil)
	end
end

function pumpkinhat_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "hat_pumpkin")
	if not TheWorld.ismastersim then
		return
	end
	inst:OnPumpkinHatSkinChanged(build_name)
end
function pumpkinhat_clear_fn(inst)
    basic_clear_fn(inst, "hat_pumpkin")
	inst:OnPumpkinHatSkinChanged(nil)
end

function hermitcrab_init_fn(inst, build_name)
	basic_init_fn(inst, build_name, "hermitcrab_build")
end

function hermitcrab_clear_fn(inst)
	basic_clear_fn(inst, "hermitcrab_build")
end

function hermithouse_ornament_init_fn(inst, build_name)
    inst:AddOrRemoveTag("hermithouse_winter_ornament", SKINS_EVENTLOCK[build_name] == SPECIAL_EVENTS.WINTERS_FEAST)
	basic_init_fn(inst, build_name, "hermithouse_ornament_shell")
	inst.AnimState:SetBank(build_name or "hermithouse_ornament_shell")
	if not TheWorld.ismastersim then
		return
	end
    AddSkinSounds(inst)
	if inst.OnHermitHouseOrnamentSkinChanged then
		inst:OnHermitHouseOrnamentSkinChanged(build_name)
	end
end
function hermithouse_ornament_clear_fn(inst)
    inst:RemoveTag("hermithouse_winter_ornament")
	basic_clear_fn(inst, "hermithouse_ornament_shell")
	inst.AnimState:SetBank("hermithouse_ornament_shell")
    RemoveSkinSounds(inst)
	if inst.OnHermitHouseOrnamentSkinChanged then
		inst:OnHermitHouseOrnamentSkinChanged(nil)
	end
end

function hermitcrab_lightpost_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "hermitcrab_lightpost")
    LanternPostCommonInit(inst)
    if inst.OnHermitLightPostSkinChanged then
		inst:OnHermitLightPostSkinChanged(inst:GetSkinName())
	end
end
function hermitcrab_lightpost_clear_fn(inst)
    basic_clear_fn(inst, "hermitcrab_lightpost")
    LanternPostClearInit(inst)
    if inst.OnHermitLightPostSkinChanged then
		inst:OnHermitLightPostSkinChanged(nil)
	end
end

function hermithotspring_init_fn(inst, build_name)
	--V2C: purposely NOT calling calling the basic fns that changes our build
	--defined on server hotspring/constr
	--defined on server/client placer
	if inst.OnHermitHotSpringSkinChanged then
		inst:OnHermitHotSpringSkinChanged(build_name)
	end
end
hermithotspring_clear_fn = hermithotspring_init_fn
hermithotspring_constr_init_fn = hermithotspring_init_fn
hermithotspring_constr_clear_fn = hermithotspring_init_fn

function hermithouse_init_fn(inst, build_name)
	basic_init_fn(inst, build_name, "hermitcrab_home")
	if inst.OnHermitHouseSkinChanged then
		inst:OnHermitHouseSkinChanged(build_name)
	end
end
function hermithouse_clear_fn(inst)
	basic_clear_fn(inst, "hermitcrab_home")
	if inst.OnHermitHouseSkinChanged then
		inst:OnHermitHouseSkinChanged(nil)
	end
end
hermithouse2_init_fn = hermithouse_init_fn
hermithouse2_clear_fn = hermithouse_clear_fn
hermithouse_construction1_init_fn = hermithouse_init_fn
hermithouse_construction1_clear_fn = hermithouse_clear_fn
hermithouse_construction2_init_fn = hermithouse_init_fn
hermithouse_construction2_clear_fn = hermithouse_clear_fn
hermithouse_construction3_init_fn = hermithouse_init_fn
hermithouse_construction3_clear_fn = hermithouse_clear_fn

function hermit_chair_rocking_init_fn(inst, build_name)
	basic_init_fn(inst, build_name, "hermit_chair_rocking")
	if not TheWorld.ismastersim then
		return
	end
	if inst.back then
		inst.back.AnimState:OverrideItemSkinSymbol("chair_parts", build_name, "chair_parts", inst.GUID, "hermit_chair_rocking")
	end
end
function hermit_chair_rocking_clear_fn(inst)
	basic_clear_fn(inst, "hermit_chair_rocking")
	if inst.back then
		inst.back.AnimState:ClearOverrideSymbol("chair_parts")
	end
end

function hermitcrab_teashop_init_fn(inst, build_name)
    basic_init_fn(inst, build_name, "hermitcrab_teashop")
    if inst.front then
        basic_init_fn(inst.front, build_name, "hermitcrab_teashop")
    end
end

function hermitcrab_teashop_clear_fn(inst)
    basic_clear_fn(inst, "hermitcrab_teashop")
    if inst.front then
        basic_clear_fn(inst.front, "hermitcrab_teashop")
    end
end

function CreatePrefabSkin(name, info)
    local prefab_skin = Prefab(name, nil, info.assets, info.prefabs)
    prefab_skin.is_skin = true

    --Hack to deal with mods with bad data. Type is now required, and who knows how many character mods are missing this field.
    if info.type == nil then
        info.type = "base"
    end

    prefab_skin.base_prefab         = info.base_prefab
    prefab_skin.type                = info.type
    prefab_skin.skin_tags           = info.skin_tags
    prefab_skin.init_fn             = info.init_fn
    prefab_skin.build_name_override = info.build_name_override
    prefab_skin.bigportrait         = info.bigportrait
    prefab_skin.rarity              = info.rarity
    prefab_skin.rarity_modifier     = info.rarity_modifier
    prefab_skin.skins               = info.skins
    prefab_skin.skin_sound          = info.skin_sound
    prefab_skin.is_restricted       = info.is_restricted
    prefab_skin.granted_items       = info.granted_items
	prefab_skin.marketable			= info.marketable
    prefab_skin.release_group       = info.release_group
    prefab_skin.linked_beard        = info.linked_beard
    prefab_skin.share_bigportrait_name = info.share_bigportrait_name
    prefab_skin.is_npc_base         = info.is_npc_base

    if info.torso_tuck_builds ~= nil then
        for _,base_skin in pairs(info.torso_tuck_builds) do
            BASE_TORSO_TUCK[base_skin] = "full"
        end
    end

    if info.torso_untuck_builds ~= nil then
        for _,base_skin in pairs(info.torso_untuck_builds) do
            BASE_TORSO_TUCK[base_skin] = "untucked"
        end
    end

    if info.torso_untuck_wide_builds ~= nil then
        for _,base_skin in pairs(info.torso_untuck_wide_builds) do
            BASE_TORSO_TUCK[base_skin] = "untucked_wide"
        end
    end

    if info.has_alternate_for_body ~= nil then
        for _,base_skin in pairs(info.has_alternate_for_body) do
            BASE_ALTERNATE_FOR_BODY[base_skin] = true
        end
    end

    if info.has_alternate_for_skirt ~= nil then
        for _,base_skin in pairs(info.has_alternate_for_skirt) do
            BASE_ALTERNATE_FOR_SKIRT[base_skin] = true
        end
    end

    if info.one_piece_skirt_builds ~= nil then
        for _,base_skin in pairs(info.one_piece_skirt_builds) do
            ONE_PIECE_SKIRT[base_skin] = true
        end
    end

    if info.legs_cuff_size ~= nil then
        for base_skin,size in pairs(info.legs_cuff_size) do
            BASE_LEGS_SIZE[base_skin] = size
        end
    end

    if info.feet_cuff_size ~= nil then
        for base_skin,size in pairs(info.feet_cuff_size) do
            BASE_FEET_SIZE[base_skin] = size
        end
    end

    if info.skin_sound ~= nil then
        SKIN_SOUND_FX[name] = info.skin_sound
    end

    if info.fx_prefab ~= nil then
        SKIN_FX_PREFAB[name] = info.fx_prefab
    end

    if info.type ~= "base" or info.is_npc_base then
        prefab_skin.clear_fn = _G[prefab_skin.base_prefab.."_clear_fn"]
    end

    return prefab_skin
end

-- Testing and viewing skins on a more close level.
if CAN_USE_DBUI then
    require("dbui_no_package/debug_skins_data/hooks").Hooks("prefabskin")
end
