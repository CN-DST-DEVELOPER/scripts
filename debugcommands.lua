local scrapbookprefabs = require("scrapbook_prefabs")

function d_spawnlist(list, spacing, fn)
    local created = {}
	spacing = spacing or 2
	local num_wide = math.ceil(math.sqrt(#list))

	local pt = ConsoleWorldPosition()
	pt.x = pt.x - num_wide * 0.5 * spacing
	pt.z = pt.z - num_wide * 0.5 * spacing

	for y = 0, num_wide-1 do
		for x = 0, num_wide-1 do
			if list[(y*num_wide + x + 1)] then
				local prefab = list[(y*num_wide + x + 1)]
				local count = 1
				local item_fn = nil
				if type(prefab) == "table" then
					count = prefab[2]
					item_fn = prefab[3]
					prefab = prefab[1]
				end
				local inst = SpawnPrefab(prefab)
				if inst ~= nil then
                    table.insert(created, inst)
					inst.Transform:SetPosition((pt + Vector3(x*spacing, 0, y*spacing)):Get())
					if count > 1 then
						if inst.components.stackable then
							inst.components.stackable:SetStackSize(count)
						end
					end
					if item_fn ~= nil then
						item_fn(inst)
					end
					if fn ~= nil then
						fn(inst)
					end
				end
			end
		end
	end
    return created
end

function d_playeritems()
	local items = {}
	for prefab, recipe in pairs(AllRecipes) do
		if recipe.builder_tag and recipe.placer == nil and prefab:find("_builder") == nil then
			items[recipe.builder_tag] = items[recipe.builder_tag] or {}
			table.insert(items[recipe.builder_tag], prefab)
		end
	end
	local items_sorted = {}
	for tag, prefabs in pairs(items) do
		table.insert(items_sorted, tag)
	end
	table.sort(items_sorted)
	local tospawn = {}
	for _, tag in ipairs(items_sorted) do
		table.sort(items[tag])
		for _, prefab in ipairs(items[tag]) do
			if Prefabs[prefab] ~= nil then
				table.insert(tospawn, prefab)
			end
		end
	end
	d_spawnlist(tospawn, 1.5)
end

function d_allmutators()
    c_give("mutator_warrior")
    c_give("mutator_dropper")
    c_give("mutator_hider")
    c_give("mutator_spitter")
    c_give("mutator_moon")
    c_give("mutator_water")
end

function d_allcircuits()
    local module_defs = require("wx78_moduledefs").module_definitions

    local pt = ConsoleWorldPosition()
    local spacing, num_wide = 2, math.ceil(math.sqrt(#module_defs))

    for y = 0, num_wide - 1 do
        for x = 0, num_wide - 1 do
            local def = module_defs[(y*num_wide) + x + 1]
            local circuit = SpawnPrefab("wx78module_"..def.name)
            if circuit ~= nil then
                local spacing_vec = Vector3(x * spacing, 0, y * spacing)
                circuit.Transform:SetPosition((pt + spacing_vec):Get())
            end
        end
    end
end

function d_allheavy()
	local heavy_objs = {
		"cavein_boulder",
		"sunkenchest",
		"sculpture_knighthead",
		"glassspike",
		"moon_altar_idol",
		"oceantreenut",
		"shell_cluster",
		"potato_oversized",
		"chesspiece_knight_stone",
		"chesspiece_knight_marble",
		"chesspiece_knight_moonglass",
		"potatosack"
	}

	local x,y,z = ConsoleWorldPosition():Get()
	local start_x = x
	for i,v in ipairs(heavy_objs) do
		local obj = SpawnPrefab(v)
		obj.Transform:SetPosition(x,y,z)

		x = x + 2.5
		if i == 6 then
			z = z + 2.5
			x = start_x
		end
	end
end

function d_spiders()
    local spiders = {
        "spider",
        "spider_warrior",
        "spider_dropper",
        "spider_hider",
        "spider_spitter",
        "spider_moon",
        "spider_healer",
    }

    for i,v in ipairs(spiders) do
        local spider = c_spawn(v)
        spider.components.follower:SetLeader(ThePlayer)
    end
    c_give("spider_water")
end

function d_particles()
    local emittingfx = {
        "cane_candy_fx",
        "cane_harlequin_fx",
        "cane_victorian_fx",
        "eyeflame",
        "lighterfire_haunteddoll",
        "lighterfire",
        "lunar_goop_cloud_fx",
        "thurible_smoke",
        "torchfire",
        "torchfire_barber",
        "torchfire_carrat",
        "torchfire_nautical",
        "torchfire_pillar",
        "torchfire_pronged",
        "torchfire_rag",
        "torchfire_shadow",
        "torchfire_spooky",
        "torchfire_yotrpillowfight",
        -- Particles below need special handling to function.
        --"frostbreath",
        --"lunarrift_crystal_spawn_fx",
        --"nightsword_curve_fx",
        --"nightsword_lightsbane_fx",
        --"nightsword_sharp_fx",
        --"nightsword_wizard_fx",
        --"reviver_cupid_beat_fx",
        --"reviver_cupid_glow_fx",
    }
    local overridespeed = { -- Some particles want speed to emit.
        cane_harlequin_fx = PI2 * FRAMES,
        cane_victorian_fx = PI2 * FRAMES,
    }
    local created = d_spawnlist(emittingfx, 6)
    local r = 1.5
    for _, v in ipairs(created) do
        v._d_pos = v:GetPosition()
        v._d_theta = 0
        v.persists = false

        local labeler = c_spawn("razor")
        labeler.Transform:SetPosition(v._d_pos:Get())
        labeler.persists = false
        labeler.AnimState:SetScale(0, 0)

        local label = labeler.entity:AddLabel()
        label:SetFontSize(12)
        label:SetFont(BODYTEXTFONT)
        label:SetWorldOffset(0, 0, 0)
        label:SetText(v.prefab)
        label:SetColour(1, 1, 1)
        label:Enable(true)

        v:DoPeriodicTask(FRAMES, function()
            v._d_theta = v._d_theta + (overridespeed[v.prefab] or PI * 0.5 * FRAMES)
            v.Transform:SetPosition(v._d_pos.x + r * math.cos(v._d_theta), 0, v._d_pos.z + r * math.sin(v._d_theta))
        end)
    end
end

function d_decodedata(path)
    print("DECODING",path)
    TheSim:GetPersistentString(path, function(load_success, str)
        if load_success then
            print("LOADED...")
            TheSim:SetPersistentString(path.."_decoded", str, false, function()
                print("SAVED!")
            end)
        else
            print("ERROR LOADING FILE! (wrong path?)")
        end
    end)
end

function d_riftspawns()
    c_announce("Rift open, 10s for spawning..")
    if TheWorld:HasTag("cave") then
        TheWorld:PushEvent("shadowrift_opened")
    else
        TheWorld:PushEvent("lunarrift_opened")
    end
    TheWorld:DoTaskInTime(10, function()
        c_announce("Rifts Spawning..")
        for i = 1, 200 do
            TheWorld.components.riftspawner:SpawnRift()
        end
        TheWorld.components.riftspawner:DebugHighlightRifts()
    end)
end

function d_lunarrift()
    local riftspawner = TheWorld.components.riftspawner
    riftspawner:EnableLunarRifts()
    local pos = ConsoleWorldPosition()
    local x, y, z = TheWorld.Map:GetTileCenterPoint(pos:Get())
    pos.x, pos.y, pos.z = x, y, z
    riftspawner:SpawnRift(pos)
end

function d_shadowrift()
    local riftspawner = TheWorld.components.riftspawner
    riftspawner:EnableShadowRifts()
    local pos = ConsoleWorldPosition()
    local x, y, z = TheWorld.Map:GetTileCenterPoint(pos:Get())
    pos.x, pos.y, pos.z = x, y, z
    riftspawner:SpawnRift(pos)
end

function d_oceanarena()
    local sharkboimanager = TheWorld.components.sharkboimanager
    if sharkboimanager == nil then
        c_announce("Missing sharkboimanager component in TheWorld!")
        return
    end

    sharkboimanager.TEMP_DEBUG_RATE = true
    sharkboimanager:FindAndPlaceOceanArenaOverTime()
end

local function d_exploreX(filterfn, precision)
    precision = math.floor(precision or 5)
    local player = ConsoleCommandPlayer()
    if not player then
        c_announce("Not playing as a character.")
        return
    end
    local map = TheWorld.Map
    local TileGroupManager = TileGroupManager
    local w, h = map:GetSize()
    for tx = 0, w, precision do
        for ty = 0, h, precision do
            local tile = map:GetTile(tx, ty)
            if filterfn(tile, tx, ty) then
                local x, y, z = map:GetTileCenterPoint(tx, ty)
                player.player_classified.MapExplorer:RevealArea(x, 0, z)
            end
        end
    end
end
function d_exploreland()
    d_exploreX(function(tile, tx, ty)
        return TileGroupManager:IsLandTile(tile)
    end)
end
function d_exploreocean()
    d_exploreX(function(tile, tx, ty)
        return TileGroupManager:IsOceanTile(tile)
    end)
end
function d_explore_printunseentiles()
    local player = ConsoleCommandPlayer()
    d_exploreX(function(tile, tx, ty)
        if not TileGroupManager:IsInvalidTile(tile) and not TileGroupManager:IsOceanTile(tile) and not player:CanSeeTileOnMiniMap(tx, ty) then -- Same logic from engine with search tag [STMSTCC]
            local x, y, z = TheWorld.Map:GetTileCenterPoint(tx, ty)
            print("Unseen tile at", x, z)
        end
        return false
    end, 1)
end

local TELEPORTBOAT_ITEM_MUST_TAGS = {"_inventoryitem",}
local TELEPORTBOAT_ITEM_CANT_TAGS = {"FX", "NOCLICK", "DECOR", "INLIMBO",}
local TELEPORTBOAT_BLOCKER_CANT_TAGS = {"FX", "NOCLICK", "DECOR", "INLIMBO", "_inventoryitem",}
function d_teleportboat(x, y, z)
    local player = ConsoleCommandPlayer()
    if not player then
        c_announce("Not playing as a character.")
        return
    end

    local boat = player:GetCurrentPlatform()
    if boat == nil or not boat:HasTag("boat") then
        c_announce("Not on a boat.")
        return
    end

    if x == nil then
        x, y, z = ConsoleWorldPosition():Get()--TheWorld.Map:GetTileCenterPoint(ConsoleWorldPosition():Get())
    end
    local boatradius = boat:GetSafePhysicsRadius()
    local blocked_ents = TheSim:FindEntities(x, y, z, boatradius + MAX_PHYSICS_RADIUS, nil, TELEPORTBOAT_BLOCKER_CANT_TAGS) -- NOTES(JBK): Add another MAX_PHYSICS_RADIUS for the other entity.
    if blocked_ents[1] then
        c_announce(string.format("Exit is blocked by %s", tostring(blocked_ents[1])))
        return
    end
    local item_ents = TheSim:FindEntities(x, y, z, boatradius, TELEPORTBOAT_ITEM_MUST_TAGS, TELEPORTBOAT_ITEM_CANT_TAGS)

    boat.Physics:Teleport(x, y, z)
    if boat.boat_item_collision then
        -- NOTES(JBK): This must also teleport or it will fling items off of it in a comical fashion from the physics constraint it has.
        boat.boat_item_collision.Physics:Teleport(x, y, z)
    end
    for _, ent in ipairs(item_ents) do
        ent.components.inventoryitem:SetLanded(false, true)
    end

    local walkableplatform = boat.components.walkableplatform
    if walkableplatform ~= nil then
        local players = walkableplatform:GetPlayersOnPlatform()
        for player_on_platform in pairs(players_on_platform) do
            player_on_platform:SnapCamera()
        end
    end
end

function d_breakropebridges(delaytime)
    delaytime = type(delaytime) == "number" and delaytime or nil
    local ropebridgemanager = TheWorld.components.ropebridgemanager
    if not ropebridgemanager then
        return
    end

    local _map = TheWorld.Map
    local breakdata
    if delaytime then
        breakdata = {
            fxtime = delaytime,
        }
        breakdata.shaketime = breakdata.fxtime - 1
        breakdata.destroytime = breakdata.fxtime + 70 * FRAMES
    end
    for i, _ in pairs(ropebridgemanager.duration_grid.grid) do
        local tile_x, tile_y = ropebridgemanager.duration_grid:GetXYFromIndex(i)
        local x, y, z = _map:GetTileCenterPoint(tile_x, tile_y)
        if delaytime then
            ropebridgemanager:QueueDestroyForRopeBridgeAtPoint(x, y, z, breakdata)
        else
            ropebridgemanager:DestroyRopeBridgeAtPoint(x, y, z)
        end
    end
end

function d_rabbitking(kind)
    local player = ConsoleCommandPlayer()
    if not (player and TheWorld.ismastersim) then
        return
    end
    local rabbitkingmanager = TheWorld.components.rabbitkingmanager
    if not rabbitkingmanager then
        return
    end
    if kind then
        if type(kind) == "string" then
            kind = kind:gsub("rabbitking", ""):gsub("_", "")
            if Prefabs["rabbitking_" .. kind] == nil then
                c_announce("Rabbit King kind is invalid: " .. kind)
                kind = nil
            end
        else
            kind = nil
        end
    end
    local success, reason = rabbitkingmanager:CreateRabbitKingForPlayer(player, nil, kind)
    if not success then
        c_announce("Failed to create Rabbit King: " .. tostring(reason))
    end
end

function d_fullmoon()
    if TheWorld.ismastersim then
        TheWorld:PushEvent("ms_setmoonphase", {moonphase = "full", iswaxing = false})
    end
end

function d_newmoon()
    if TheWorld.ismastersim then
        TheWorld:PushEvent("ms_setmoonphase", {moonphase = "new", iswaxing = true})
    end
end

function d_unlockaffinities()
    TheGenericKV:SetKV("fuelweaver_killed", "1")
    TheGenericKV:SetKV("celestialchampion_killed", "1")
end

function d_resetskilltree()
    local player = ConsoleCommandPlayer()

    if not (player and TheWorld.ismastersim) then
        return
    end

    local skilltreeupdater = player.components.skilltreeupdater
    local skilldefs = require("prefabs/skilltree_defs").SKILLTREE_DEFS[player.prefab]
    if skilldefs ~= nil then
        local attempts = 50
        while attempts > 0 do -- FIXME(JBK): This needs to be done in skilltreeupdater and carefully handled for server and client sync.
            local keepgoing = false
            for skill, data in pairs(skilldefs) do
                if data.rpc_id then
                    if skilltreeupdater:IsActivated(skill) then
                        keepgoing = true
                        skilltreeupdater:DeactivateSkill(skill)
                    end
                end
            end
            if not keepgoing then
                break
            end
            attempts = attempts - 1
        end
    end

    skilltreeupdater:AddSkillXP(9999999)
end

function d_reloadskilltreedefs()
    require("prefabs/skilltree_defs").DEBUG_REBUILD()
end

function d_printskilltreestringsforcharacter(character)
    character = character or ConsoleCommandPlayer().prefab
    local strings = STRINGS.SKILLTREE[string.upper(character)]

    local skilldefs = require("prefabs/skilltree_defs").SKILLTREE_DEFS[character]

    local str = ""

    for name, data in orderedPairs(skilldefs) do
        local uppercase_name = string.upper(name)

        if data.lock_open == nil and strings[uppercase_name.."_TITLE"] == nil then
            str = string.format('%s%s_TITLE = "%s",\n', str, uppercase_name, strings[uppercase_name.."_TITLE"] or "TODO")
        end

        if strings[uppercase_name.."_DESC"] == nil then
            str = string.format('%s%s_DESC = "%s",\n', str, uppercase_name, strings[uppercase_name.."_DESC"] or "TODO")
        end
    end

    print("\n\n"..str)
end

function d_togglelunarhail()
    local riftspawner = TheWorld.components.riftspawner

    if not riftspawner:GetLunarRiftsEnabled() then
        riftspawner:EnableLunarRifts()
    end

    if not riftspawner:IsLunarPortalActive() then
        riftspawner:OnRiftTimerDone()
    end

    TheWorld.net.components.weather:LongUpdate(TUNING.LUNARHAIL_EVENT_COOLDOWN)
end

function d_allsongs()
    c_give("battlesong_durability")
    c_give("battlesong_healthgain")
    c_give("battlesong_sanitygain")
    c_give("battlesong_sanityaura")
    c_give("battlesong_fireresistance")

    c_give("battlesong_instant_taunt")
    c_give("battlesong_instant_panic")
end

function d_allstscostumes()
    c_give("mask_dollhat")
    c_give("mask_dollbrokenhat")
    c_give("mask_dollrepairedhat")
    c_give("costume_doll_body")

    c_give("mask_blacksmithhat")
    c_give("costume_blacksmith_body")

    c_give("mask_mirrorhat")
    c_give("costume_mirror_body")

    c_give("mask_queenhat")
    c_give("costume_queen_body")

    c_give("mask_kinghat")
    c_give("costume_king_body")

    c_give("mask_treehat")
    c_give("costume_tree_body")

    c_give("mask_foolhat")
    c_give("costume_fool_body")
end

function d_domesticatedbeefalo(tendency, saddle)
    local beef = c_spawn('beefalo')
    beef.components.domesticatable:DeltaDomestication(1)
    beef.components.domesticatable:DeltaObedience(0.5)
    beef.components.domesticatable:DeltaTendency(TENDENCY[tendency] or TENDENCY.DEFAULT, 1)
    beef:SetTendency()
    beef.components.domesticatable:BecomeDomesticated()
    beef.components.rideable:SetSaddle(nil, SpawnPrefab(saddle or "saddle_basic"))
end

function d_domestication(domestication, obedience)
    if c_sel().components.domesticatable == nil then
        print("Selected ent not domesticatable")
    end
    if domestication ~= nil then
        c_sel().components.domesticatable:DeltaDomestication(domestication - c_sel().components.domesticatable:GetDomestication())
    end
    if obedience ~= nil then
        c_sel().components.domesticatable:DeltaObedience(obedience - c_sel().components.domesticatable:GetObedience())
    end
end

function d_testwalls()
    local walls = {
        "stone",
        "wood",
        "hay",
        "ruins",
        "moonrock",
    }
    local sx,sy,sz = ConsoleCommandPlayer().Transform:GetWorldPosition()
    for i,mat in ipairs(walls) do
        for j = 0,4 do
            local wall = SpawnPrefab("wall_"..mat)
            wall.Transform:SetPosition(sx + (i*6), sy, sz + j)
            wall.components.health:SetPercent(j*0.25)
        end
        for j = 5,15 do
            local wall = SpawnPrefab("wall_"..mat)
            wall.Transform:SetPosition(sx + (i*6), sy, sz + j)
            wall.components.health:SetPercent(j <= 11 and 1 or 0.5)
        end
    end
end


function d_testruins()
    ConsoleCommandPlayer().components.builder:UnlockRecipesForTech({SCIENCE = 2, MAGIC = 2})
    c_give("log", 20)
    c_give("flint", 20)
    c_give("twigs", 20)
    c_give("cutgrass", 20)
    c_give("lightbulb", 5)
    c_give("healingsalve", 5)
    c_give("batbat")
    c_give("icestaff")
    c_give("firestaff")
    c_give("tentaclespike")
    c_give("slurtlehat")
    c_give("armorwood")
    c_give("minerhat")
    c_give("lantern")
    c_give("backpack")
end

function d_combatgear()
    c_give("armorwood")
    c_give("footballhat")
    c_give("spear")
end

function d_teststate(state)
    c_sel().sg:GoToState(state)
end

function d_anim(animname, loop)
    if GetDebugEntity() then
        GetDebugEntity().AnimState:PlayAnimation(animname, loop or false)
    else
        print("No DebugEntity selected")
    end
end

function d_light(c1, c2, c3)
    TheSim:SetAmbientColour(c1, c2 or c1, c3 or c1)
end

local COMBAT_TAGS = {"_combat"}
function d_combatsimulator(prefab, count, force)
    count = count or 1

    local x,y,z = ConsoleWorldPosition():Get()
    local MakeBattle = nil
    MakeBattle = function()
        local creature = DebugSpawn(prefab)
        creature:ListenForEvent("onremove", MakeBattle)
        creature.Transform:SetPosition(x,y,z)
        if creature.components.knownlocations then
            creature.components.knownlocations:RememberLocation("home", {x=x,y=y,z=z})
        end
        if force then
            local target = FindEntity(creature, 20, nil, COMBAT_TAGS)
            if target then
                creature.components.combat:SetTarget(target)
            end
            creature:ListenForEvent("droppedtarget", function()
                local target = FindEntity(creature, 20, nil, COMBAT_TAGS)
                if target then
                    creature.components.combat:SetTarget(target)
                end
            end)
        end
    end

    for i=1,count do
        MakeBattle()
    end
end

function d_spawn_ds(prefab, scenario)
    local inst = c_spawn(prefab)
    if not inst then
        print("Need to select an entity to apply the scenario to.")
        return
    end

    if inst.components.scenariorunner then
        inst.components.scenariorunner:ClearScenario()
    end

    -- force reload the script -- this is for testing after all!
    package.loaded["scenarios/"..scenario] = nil

    inst:AddComponent("scenariorunner")
    inst.components.scenariorunner:SetScript(scenario)
    inst.components.scenariorunner:Run()
end



---------------------------------------------------
------------ skins functions --------------------
---------------------------------------------------

--For testing legacy skin DLC popup
--AddNewSkinDLCEntitlement("pack_oni_gift") MakeSkinDLCPopup()

local TEST_ITEM_NAME = "birdcage_pirate"
function d_test_thank_you(param)
	local ThankYouPopup = require "screens/thankyoupopup"
	local SkinGifts = require("skin_gifts")
	TheFrontEnd:PushScreen(ThankYouPopup({{ item = param or TEST_ITEM_NAME, item_id = 0, gifttype = SkinGifts.types[param or TEST_ITEM_NAME] or "DEFAULT" }}))
end
function d_test_skins_popup(param)
	local SkinsItemPopUp = require "screens/skinsitempopup"
	TheFrontEnd:PushScreen( SkinsItemPopUp(param or TEST_ITEM_NAME, "Peter", {1.0, 0.2, 0.6, 1.0}) )
end
function d_test_skins_announce(param)
	Networking_SkinAnnouncement("Peter", {1.0, 0.2, 0.6, 1.0}, param or TEST_ITEM_NAME)
end
function d_test_skins_gift(param)
	local GiftItemPopUp = require "screens/giftitempopup"
	TheFrontEnd:PushScreen( GiftItemPopUp(ThePlayer, { param or TEST_ITEM_NAME }, { 0 }) )
end

function d_test_mystery_box(params)
    local params = params or {}
    local ItemBoxOpenerPopup = require "screens/redux/itemboxopenerpopup"

    local options = {
        allow_cancel = params.allow_cancel,
        box_build = params.box_build or "box_mystery_classic",
    }

    if options.allow_cancel == nil then
        options.allow_cancel = true
    end

    TheFrontEnd:PushScreen(ItemBoxOpenerPopup(options, function(success_cb) success_cb(GetPurchasePackDisplayItems(params.skin_pack or "pack_container_items")) end))
end

function d_print_skin_info()

	print("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~")

    local a = {
        "campfire_cabin",
        "armor_wood_roman",
        "spear_northern",
        "pickaxe_northern"
    }

    for _,v in pairs(a) do
        print( GetSkinName(v), GetSkinUsableOnString(v) )
	end

    print("~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~~")
end

function d_skin_mode(mode)
    ConsoleCommandPlayer().components.skinner:SetSkinMode(mode)
end

function d_skin_name(name)
    ConsoleCommandPlayer().components.skinner:SetSkinName(name)
end

function d_clothing(name)
    ConsoleCommandPlayer().components.skinner:SetClothing(name)
end
function d_clothing_clear(type)
    ConsoleCommandPlayer().components.skinner:ClearClothing(type)
end

function d_cycle_clothing()
    local skinslist = TheInventory:GetFullInventory()

    local idx = 1
    local task = nil

    ConsoleCommandPlayer().cycle_clothing_task = ConsoleCommandPlayer():DoPeriodicTask(10,
        function()
            local type, name = GetTypeForItem(skinslist[idx].item_type)
            --print("showing clothing idx ", idx, name, type, #skinslist)
            if (type ~= "base" and type ~= "item") then
                c_clothing(name)
            end

            if idx < #skinslist then
                idx = idx + 1
            else
                print("Ending cycle")
                ConsoleCommandPlayer().cycle_clothing_task:Cancel()
            end
        end)

end

function d_sinkhole()
	c_spawn("antlion_sinkhole"):PushEvent("startcollapse")
end

function d_stalkersetup()
	local mound = c_spawn("fossil_stalker")
	--mound.components.workable:SetWorkLeft(mound.components.workable.maxwork - 1)
	for i = 1, (mound.components.workable.maxwork - 1) do
		mound.form = 1
		mound.components.repairable.onrepaired(mound)
	end

	c_give "shadowheart"
	c_give "atrium_key"
end

function d_resetruins()
	TheWorld:PushEvent("resetruins")
end

-- Get the widget selected by the debug widget editor (WidgetDebug).
-- Try d_getwidget():ScaleTo(3,1,.7)
function d_getwidget()
    return TheFrontEnd.widget_editor.debug_widget_target
end

function d_halloween()
	local spacing = 2
	local num_wide = math.ceil(math.sqrt(NUM_TRINKETS))

	for y = 0, num_wide-1 do
		for x = 0, num_wide-1 do
			local inst = SpawnPrefab("trinket_"..(y*num_wide + x + 1))
			if inst ~= nil then
				print(x*spacing,  y*spacing)
				inst.Transform:SetPosition((ConsoleWorldPosition() + Vector3(x*spacing, 0, y*spacing)):Get())
			end
		end
	end

	local candy_wide = math.ceil(math.sqrt(NUM_HALLOWEENCANDY))
	for y = 0, candy_wide-1 do
		for x = 0, candy_wide-1 do
			local inst = SpawnPrefab("halloweencandy_"..(y*candy_wide + x + 1))
			if inst ~= nil then
				print(x*spacing,  y*spacing)
				inst.Transform:SetPosition((ConsoleWorldPosition() + Vector3((x + num_wide)*spacing, 0, (y+num_wide)*spacing)):Get())
			end
		end
	end
end

function d_potions()
	local all_potions = {"halloweenpotion_bravery_small", "halloweenpotion_bravery_large", "halloweenpotion_health_small",  "halloweenpotion_health_large",
						 "halloweenpotion_sanity_small", "halloweenpotion_sanity_large", "halloweenpotion_embers",  "halloweenpotion_sparks",  "livingtree_root"}

	local spacing = 2
	local num_wide = math.ceil(math.sqrt(#all_potions))

	for y = 0, num_wide-1 do
		for x = 0, num_wide-1 do
			local inst = SpawnPrefab(all_potions[(y*num_wide + x + 1)])
			if inst ~= nil then
				inst.Transform:SetPosition((ConsoleWorldPosition() + Vector3(x*spacing, 0, y*spacing)):Get())
			end
		end
	end
end

function d_weirdfloaters()
    local weird_float_items =
    {
        "abigail flower",   "axe",              "batbat",       "blowdart_fire",    "blowdart_pipe",    "blowdart_sleep",
        "blowdart_walrus",  "blowdart_yellow",  "boomerang",    "brush",            "bugnet",           "cane",
        "firestaff",        "fishingrod",       "glasscutter",  "goldenaxe",        "goldenpickaxe",
        "goldenshovel",     "grass_umbrella",   "greenstaff",   "hambat",           "hammer",           "houndstooth",
        "houndwhistle",     "icestaff",         "lucy",         "miniflare",        "moonglassaxe",     "multitool_axe_pickaxe",
        "nightstick",       "nightsword",       "opalstaff",    "orangestaff",      "panflute",         "perdfan",
        "pickaxe",          "pitchfork",        "razor",        "redlantern",       "shovel",           "spear",
        "spear_wathgrithr", "staff_tornado",    "telestaff",    "tentaclespike",    "trap",             "umbrella",
        "yellowstaff",      "yotp_food3",
    }

    local spacing = 2
    local num_wide = math.ceil(math.sqrt(#weird_float_items))

    for y = 0, num_wide - 1 do
        for x = 0, num_wide - 1 do
            local inst = SpawnPrefab(weird_float_items[y*num_wide + x + 1])
            if inst ~= nil then
                inst.Transform:SetPosition((ConsoleWorldPosition() + Vector3(x*spacing, 0, y*spacing)):Get())
            end
        end
    end
end

function d_wintersfeast()
	local all_items = GetAllWinterOrnamentPrefabs()
	local spacing = 2
	local num_wide = math.ceil(math.sqrt(#all_items))

	for y = 0, num_wide-1 do
		for x = 0, num_wide-1 do
			local inst = SpawnPrefab(all_items[(y*num_wide + x + 1)])
			if inst ~= nil then
				inst.Transform:SetPosition((ConsoleWorldPosition() + Vector3(x*spacing, 0, y*spacing)):Get())
			end
		end
	end
end

function d_wintersfood()
    local spacing = 2
    local num_wide = math.ceil(math.sqrt(NUM_WINTERFOOD))

    for y = 0, num_wide-1 do
        for x = 0, num_wide-1 do
            local inst = SpawnPrefab("winter_food"..(y*num_wide + x + 1))
            if inst ~= nil then
                inst.Transform:SetPosition((ConsoleWorldPosition() + Vector3(x*spacing, 0, y*spacing)):Get())
            end
        end
    end
end

function d_madsciencemats()
	c_mat("halloween_experiment_bravery")
	c_mat("halloween_experiment_health")
	c_mat("halloween_experiment_hunger")
	c_mat("halloween_experiment_sanity")
	c_mat("halloween_experiment_volatile")
	c_mat("halloween_experiment_root")
end

function d_showalleventservers()
	TheFrontEnd._showalleventservers = not TheFrontEnd._showalleventservers
end

function d_lavaarena_skip()
	TheWorld:PushEvent("ms_lavaarena_endofstage", {reason="debug triggered"})
end

function d_lavaarena_speech(dialog, banter_line)
	local is_banter = string.find(string.upper(dialog), "BANTER", 1) ~= nil
	dialog = STRINGS[string.upper(dialog)]
	if dialog ~= nil then
		if is_banter then
			dialog = { dialog[banter_line or math.random(#dialog)] }
		end

		local lines = {}
		for i,v in ipairs(dialog) do
			table.insert(lines, {message=v, duration=3.5, noanim=true})
		end

		local target = TheWorld.components.lavaarenaevent:GetBoarlord()
		if target then
			target:PushEvent("lavaarena_talk", {text=lines})
		end
	end
end

function d_unlockallachievements()
	local achievements = {}
	for k, _ in pairs(EventAchievements:GetActiveAchievementsIdList()) do
		table.insert(achievements, k)
	end

	TheItems:ReportEventProgress(json.encode_compliant(
		{
			WorldID = "dev_"..tostring(math.random(9999999))..tostring(math.random(9999999)),
			Teams =
			{
				{
					Won=true,
					Points=5,
					PlayerStats=
					{
						{KU = TheNet:GetUserID(), PlaytimeMs = 100000, Custom = { UnlockAchievements = achievements }},
					}
				},
			}
		}), function(ku_tbl, success) print( "Report event:", success) dumptable(ku_tbl) end )

end

function d_unlockfoodachievements()
	local achievements = {
    	"food_001", "food_002", "food_003", "food_004", "food_005", "food_006", "food_007", "food_008", "food_009",
	    "food_010", "food_011", "food_012", "food_013", "food_014", "food_015", "food_016", "food_017", "food_018", "food_019",
	    "food_020", "food_021", "food_022", "food_023", "food_024", "food_025", "food_026", "food_027", "food_028", "food_029",
	    "food_030", "food_031", "food_032", "food_033", "food_034", "food_035", "food_036", "food_037", "food_038", "food_039",
	    "food_040", "food_041", "food_042", "food_043", "food_044", "food_045", "food_046", "food_047", "food_048", "food_049",
	    "food_050", "food_051", "food_052", "food_053", "food_054", "food_055", "food_056", "food_057", "food_058", "food_059",
		"food_060",	"food_061", "food_062", "food_063", "food_064", "food_065", "food_066", "food_067", "food_068", "food_069",
	    "food_syrup",
    }

	TheItems:ReportEventProgress(json.encode_compliant(
		{
			WorldID = "dev_"..tostring(math.random(9999999))..tostring(math.random(9999999)),
			Teams =
			{
				{
					Won=true,
					Points=5,
					PlayerStats=
					{
						{KU = TheNet:GetUserID(), PlaytimeMs = 1000, Custom = { UnlockAchievements = achievements }},
					}
				},
			}
		}), function(ku_tbl, success) print( "Report event:", success) dumptable(ku_tbl) end )

end

function d_reportevent(other_ku)
	TheItems:ReportEventProgress(json.encode_compliant(
		{
			WorldID = "dev_"..tostring(math.random(9999999))..tostring(math.random(9999999)),
			Teams =
			{
				{
					Won=true,
					Points=5,
					PlayerStats=
					{
						{KU = TheNet:GetUserID(), PlaytimeMs = 100000, Custom = { UnlockAchievements = {"scotttestdaily_d1", "wintime_30"} }},
						--{KU = other_ku or "KU_test", PlaytimeMs = 60000}
					}
				},
				--{
				--	Won=false,
				--	Points=2,
				--	PlayerStats=
				--	{
				--		{KU = "KU_test2", PlaytimeMs = 6000}
				--	}
				--}
			}
		}), function(ku_tbl, success) print( "Report event:", success) dumptable(ku_tbl) end )
end

function d_ground(ground, pt)
	ground = ground == nil and WORLD_TILES.QUAGMIRE_SOIL or
			type(ground) == "string" and WORLD_TILES[string.upper(ground)]
			or ground

	pt = pt or ConsoleWorldPosition()

    local x, y = TheWorld.Map:GetTileCoordsAtPoint(pt:Get())
    TheWorld.Map:SetTile(x, y, ground)
end

function d_portalfx()
	TheWorld:PushEvent("ms_newplayercharacterspawned", { player = ThePlayer})
end

function d_walls(width, height)
	width = math.floor(width or 10)
	height = math.floor(height or width)

	local pt = ConsoleWorldPosition()
	local left = math.floor(pt.x - width/2)
	local top = math.floor(pt.z + height/2)

	for i = 1, height do
		SpawnPrefab("wall_wood").Transform:SetPosition(left + 1, 0, top - i)
		SpawnPrefab("wall_wood").Transform:SetPosition(left + width, 0, top - i)
	end
	for i = 2, width-1 do
		SpawnPrefab("wall_wood").Transform:SetPosition(left + i, 0, top-1)
		SpawnPrefab("wall_wood").Transform:SetPosition(left + i, 0, top - height)
	end
end

-- 	hidingspot = c_select()  kitcoon = SpawnPrefab("kitcoon_deciduous") if not kitcoon.components.hideandseekhider:GoHide(hidingspot, 0) then kitcoon:Remove() end kitcoon = nil hidingspot = nil
function d_hidekitcoon()
	local hidingspot = ConsoleWorldEntityUnderMouse()
	local kitcoon = SpawnPrefab("kitcoon_deciduous")
	if not kitcoon.components.hideandseekhider:GoHide(hidingspot, 0) then
		kitcoon:Remove()
	end
end

function d_hidekitcoons()
	TheWorld.components.specialeventsetup:_SetupYearOfTheCatcoon()
end

function d_allkitcoons()
	local kitcoons =
	{
		"kitcoon_forest",
		"kitcoon_savanna",
		"kitcoon_deciduous",
		"kitcoon_marsh",
		"kitcoon_grass",
		"kitcoon_rocky",
		"kitcoon_desert",
		"kitcoon_moon",
		"kitcoon_yot",
	}

	d_spawnlist(kitcoons, 3, function(inst) inst._first_nuzzle = false end)
end

function d_allcustomhidingspots()
	local items = table.getkeys(TUNING.KITCOON_HIDING_OFFSET)
	d_spawnlist(items, 6, function(hidingspot)
		local kitcoon = SpawnPrefab("kitcoon_rocky")
		if not kitcoon.components.hideandseekhider:GoHide(hidingspot, 0) then
			kitcoon:Remove()
			hidingspot.AnimState:SetMultColour(1, 0, 0)
		end
	end)
end

function d_hunt()
    if TheWorld then
        local hunter = TheWorld.components.hunter
        if hunter then
            local player = ConsoleCommandPlayer()
            hunter:DebugForceHunt()
        end
    end
end

function d_islandstart()
	c_give("log", 12)
	c_give("rocks", 12)
	c_give("smallmeat", 2)
	c_give("meat", 2)
	c_give("rope", 2)
	c_give("cutgrass", 9)
	c_give("backpack")
	c_give("charcoal", 9)
	c_give("carrot", 3)
	c_give("berries", 12)
	c_give("pickaxe")
	c_give("axe")
	c_give(PickSomeWithDups(1, {"strawhat", "minerhat", "flowerhat"})[1])
	c_give(PickSomeWithDups(1, {"spear", "hambat", "trap"})[1])

    local MainCharacter = ConsoleCommandPlayer()
    if MainCharacter ~= nil and MainCharacter.components.sanity ~= nil then
		MainCharacter.components.sanity:SetPercent(math.random() * 0.4 + 0.2)
	end

end

function d_waxwellworker()
	local player = ConsoleCommandPlayer()
	local x, y, z = player.Transform:GetWorldPosition()

	local pet = player.components.petleash:SpawnPetAt(x, y, z, "shadowworker")
	if pet ~= nil then
		pet.components.knownlocations:RememberLocation("spawn", pet:GetPosition(), true)
	end
end

function d_waxwellprotector()
	local player = ConsoleCommandPlayer()
	local x, y, z = player.Transform:GetWorldPosition()

	local pet = player.components.petleash:SpawnPetAt(x, y, z, "shadowprotector")
	if pet ~= nil then
		pet.components.knownlocations:RememberLocation("spawn", pet:GetPosition(), true)
	end
end

function d_boatitems()
    c_spawn("boat_item")
    c_spawn("mast_item", 3)
    c_spawn("anchor_item")
    c_spawn("steeringwheel_item")
    c_spawn("oar")
end

function d_giveturfs()
    local GroundTiles = require("worldtiledefs")
    for k, v in pairs(GroundTiles.turf) do
        c_give("turf_"..v.name)
    end
end

function d_turfs()
    local GroundTiles = require("worldtiledefs")

	local items = {}
	for k, v in pairs(GroundTiles.turf) do
		table.insert(items, {"turf_"..v.name, 10})
	end

	d_spawnlist(items)
end

local function _SpawnLayout_AddFn(prefab, points_x, points_y, current_pos_idx, entitiesOut, width, height, prefab_list, prefab_data, rand_offset)
    local x = (points_x[current_pos_idx] - width/2.0)  * TILE_SCALE
    local y = (points_y[current_pos_idx] - height/2.0) * TILE_SCALE

    x = math.floor(x*100) / 100.0
    y = math.floor(y*100) / 100.0

    prefab_data.x = x
    prefab_data.z = y

    prefab_data.prefab = prefab

    local ent = SpawnSaveRecord(prefab_data)

    ent:LoadPostPass(Ents, FunctionOrValue(prefab_data.data))

    if ent.components.scenariorunner ~= nil then
        ent.components.scenariorunner:Run()
    end
end

local obj_layout = require("map/object_layout")

local function AddTopologyData(topology, left, top, width, height, room_id, tags)
	local index = #topology.ids + 1
	topology.ids[index] = room_id
	topology.story_depths[index] = 0

	local node = {}
	node.area = width * height
	node.c = 1 -- colour index
	node.cent = {left + (width / 2), top + (height / 2)}
	node.neighbours = {}
	node.poly = { {left, top},
				  {left + width, top},
				  {left + width, top + height},
				  {left, top + height}
				}
	node.tags  = tags
	node.type = NODE_TYPE.Default
	node.x = node.cent[1]
	node.y = node.cent[2]

	node.validedges = {}

	topology.nodes[index] = node

	return index
end

local function AddTileNodeIdsForArea(world_map, node_index, left, top, width, height)
	for x = left, left + width do
		for y = top, top + height do
			world_map:SetTileNodeId(x, y, node_index)
		end
	end
end

function d_spawnlayout(name, data)
    local world_map = TheWorld.Map
    local layout  = obj_layout.LayoutForDefinition(name)
    local map_width, map_height = world_map:GetSize()

    local topology = TheWorld.topology
    local generated = TheWorld.generated

    local add_fn = {
        fn = _SpawnLayout_AddFn,
        args = {entitiesOut={}, width=map_width, height=map_height, rand_offset=false}
    }

    local offset = layout.ground ~= nil and (#layout.ground / 2) or 0
    local tile_size = layout.ground ~= nil and (#layout.ground)
    local size = layout.ground ~= nil and (#layout.ground * TILE_SCALE) or nil

    local pos  = ConsoleWorldPosition()
    local x, z = world_map:GetTileCoordsAtPoint(pos:Get())

    if size ~= nil then
        for i, ent in ipairs(TheSim:FindEntities(pos.x, 0, pos.z, size, nil, { "player", "INLIMBO", "FX" })) do -- Not a square, but that's fine for now.
            ent:Remove()
        end
    end

    local left, top = x-offset, z-offset

    if data and data.id then
        local tags = data.tags or {}
        local topology_node_index = AddTopologyData(topology, left * TILE_SCALE - (map_width * 0.5 * TILE_SCALE), top * TILE_SCALE - (map_height * 0.5 * TILE_SCALE), size, size, data.id, tags)
        AddTileNodeIdsForArea(world_map, topology_node_index, left + 1, top + 1, tile_size - 1, tile_size - 1)
    end

    if data and data.populate_prefab_densities and data.id then
        obj_layout.PlaceAndPopulatePrefabDensities({left, top}, name, add_fn, nil, world_map, data.id, generated.densities)
    else
        obj_layout.Place({left, top}, name, add_fn, nil, world_map)
    end
end

function d_allfish()

	local fish_defs = require("prefabs/oceanfishdef").fish
	local allfish = {"spoiled_fish", "fishmeat", "fishmeat_cooked", "fishmeat_small", "fishmeat_small_cooked"}

	local pt = ConsoleWorldPosition()
	local pst = TheWorld.Map:IsVisualGroundAtPoint(pt:Get()) and "_inv" or ""
	for k, _ in pairs(fish_defs) do
		table.insert(allfish, k .. pst)
	end

	local spacing = 2
	local num_wide = math.ceil(math.sqrt(#allfish))

	for y = 0, num_wide-1 do
		for x = 0, num_wide-1 do
			local inst = SpawnPrefab(allfish[(y*num_wide + x + 1)])
			if inst ~= nil then
				inst.Transform:SetPosition((pt + Vector3(x*spacing, 0, y*spacing)):Get())
			end
		end
	end
end

function d_fishing()
	local items = {"oceanfishingbobber_ball", "oceanfishingbobber_oval",  "twigs", "trinket_8",
					 "oceanfishingbobber_crow", "oceanfishingbobber_robin", "oceanfishingbobber_robin_winter",  "oceanfishingbobber_canary",
					 "oceanfishingbobber_goose", "oceanfishingbobber_malbatross",
				 	"oceanfishinglure_spinner_red", "oceanfishinglure_spinner_blue", "oceanfishinglure_spinner_green",
				 	"oceanfishinglure_spoon_red", "oceanfishinglure_spoon_blue", "oceanfishinglure_spoon_green",
					"oceanfishinglure_hermit_snow", "oceanfishinglure_hermit_rain", "oceanfishinglure_hermit_drowsy", "oceanfishinglure_hermit_heavy",
					 "berries", "butterflywings", "oceanfishingrod"}

	local spacing = 2
	local num_wide = math.ceil(math.sqrt(#items))

	local pt = ConsoleWorldPosition()

	for y = 0, num_wide-1 do
		for x = 0, num_wide-1 do
			local inst = SpawnPrefab(items[(y*num_wide + x + 1)])
			if inst ~= nil then
				inst.Transform:SetPosition((pt + Vector3(x*spacing, 0, y*spacing)):Get())
			end
		end
	end
end

function d_tables()
    local items = {"table_winters_feast", "table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast",
                    "table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast",
                    "table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast",
                    "table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast","table_winters_feast",}

    local spacing = 1
    local num_wide = math.ceil(math.sqrt(#items))

    local pt = ConsoleWorldPosition()

    for y = 0, num_wide-1 do
        for x = 0, num_wide-1 do
            local inst = SpawnPrefab(items[(y*num_wide + x + 1)])
            if inst ~= nil then
                inst.Transform:SetPosition((pt + Vector3(x*spacing, 0, y*spacing)):Get())
            end
        end
    end
end

function d_gofishing()
	c_give("oceanfishingrod", 1)
	c_give("oceanfishingbobber_ball", 5)
	c_give("oceanfishingbobber_robin_winter", 5)
	c_give("oceanfishingbobber_malbatross", 5)
	c_give("oceanfishinglure_spinner_red", 5)
	c_give("oceanfishinglure_spinner_green", 5)
end

function d_radius(radius, num, lifetime)
	radius = radius or 4
	num = num or math.max(5, radius*2)
	lifetime = lifetime or 10
	local delta_theta = PI2 / num

	local pt = ConsoleWorldPosition()

	for i = 1, num do

		local p = SpawnPrefab("flint")
		p.Transform:SetPosition(pt.x + radius * math.cos( i*delta_theta ), 0, pt.z - radius * math.sin( i*delta_theta ))
		p:DoTaskInTime(lifetime, p.Remove)
	end
end

function d_ratracer(speed, stamina, direction, reaction)
	local rat = DebugSpawn("carrat")
	rat._spread_stats_task:Cancel() rat._spread_stats_task = nil
	rat.components.yotc_racestats.speed = speed or math.random(TUNING.RACE_STATS.MAX_STAT_VALUE + 1) - 1
	rat.components.yotc_racestats.stamina = stamina or math.random(TUNING.RACE_STATS.MAX_STAT_VALUE + 1) - 1
	rat.components.yotc_racestats.direction = direction or math.random(TUNING.RACE_STATS.MAX_STAT_VALUE + 1) - 1
	rat.components.yotc_racestats.reaction = reaction or math.random(TUNING.RACE_STATS.MAX_STAT_VALUE + 1) - 1
	rat:_setcolorfn("RANDOM")
	c_select(rat)
	ConsoleCommandPlayer().components.inventory:GiveItem(rat)
end

function d_ratracers()
    local MainCharacter = ConsoleCommandPlayer()
	local rat

	rat = DebugSpawn("carrat")
	rat._spread_stats_task:Cancel() rat._spread_stats_task = nil
	rat.components.yotc_racestats.speed = TUNING.RACE_STATS.MAX_STAT_VALUE
	rat:_setcolorfn("white")
	MainCharacter.components.inventory:GiveItem(rat)
	rat = DebugSpawn("carrat")
	rat._spread_stats_task:Cancel() rat._spread_stats_task = nil
	rat.components.yotc_racestats.speed = 0
	rat:_setcolorfn("yellow")
	MainCharacter.components.inventory:GiveItem(rat)

	rat = DebugSpawn("carrat")
	rat._spread_stats_task:Cancel() rat._spread_stats_task = nil
	rat.components.yotc_racestats.stamina = TUNING.RACE_STATS.MAX_STAT_VALUE
	rat:_setcolorfn("green")
	MainCharacter.components.inventory:GiveItem(rat)
	rat = DebugSpawn("carrat")
	rat._spread_stats_task:Cancel() rat._spread_stats_task = nil
	rat.components.yotc_racestats.stamina = 0
	rat:_setcolorfn("brown")
	MainCharacter.components.inventory:GiveItem(rat)

	rat = DebugSpawn("carrat")
	rat._spread_stats_task:Cancel() rat._spread_stats_task = nil
	rat.components.yotc_racestats.direction = TUNING.RACE_STATS.MAX_STAT_VALUE
	rat:_setcolorfn("blue")
	MainCharacter.components.inventory:GiveItem(rat)
	rat = DebugSpawn("carrat")
	rat._spread_stats_task:Cancel() rat._spread_stats_task = nil
	rat.components.yotc_racestats.direction = 0
	rat:_setcolorfn("NEUTRAL")
	MainCharacter.components.inventory:GiveItem(rat)

	rat = DebugSpawn("carrat")
	rat._spread_stats_task:Cancel() rat._spread_stats_task = nil
	rat.components.yotc_racestats.reaction = TUNING.RACE_STATS.MAX_STAT_VALUE
	rat:_setcolorfn("purple")
	MainCharacter.components.inventory:GiveItem(rat)
	rat = DebugSpawn("carrat")
	rat._spread_stats_task:Cancel() rat._spread_stats_task = nil
	rat.components.yotc_racestats.reaction = 0
	rat:_setcolorfn("pink")
	MainCharacter.components.inventory:GiveItem(rat)
end

-- d_setup_placeholders( STRINGS.CHARACTERS.WARLY, "scripts\\speech_warly.lua" )
function d_setup_placeholders( reuse, out_file_name )
	local use_table = nil
	use_table = function( base_speech, reuse_speech )
		for k,v in pairs( base_speech ) do
			if type(v) == "string" then
				if reuse_speech ~= nil and reuse_speech[k] ~= nil then
					--do nothing
				else
					reuse_speech[k] = "TODO"
				end
			else
				--table
				if reuse_speech[k] == nil then
					reuse_speech[k] = {}
				end
				use_table( base_speech[k], reuse_speech[k])
			end
		end
	end
	use_table( STRINGS.CHARACTERS.GENERIC, reuse )

	local out_file = io.open( out_file_name, "w")

	out_file:write("return {\n")

	local write_table = nil
	write_table = function( tbl, tabs )
		for k,v in orderedPairs(tbl) do
			for i=1,tabs do out_file:write("\t") end

			if type(v) == "string" then
				local out_v = string.gsub(v, "\n", "\\n")
				out_v = string.gsub(out_v, "\"", "\\\"")
				if type(k) == "string" then
					out_file:write(k .. " = \"" .. out_v .. "\",\n")
				else
					out_file:write("\"" .. out_v .. "\",\n")
				end
			else
				out_file:write(k .. " =\n")
				for i=1,tabs do out_file:write("\t") end
				out_file:write("{\n")

				write_table( tbl[k], tabs + 1 )

				for i=1,tabs do out_file:write("\t") end
				out_file:write("},\n")
			end
		end
	end

	write_table( reuse, 1 )

	out_file:write("}")
	out_file:close()
end

function d_allshells()
	local x, y, z = TheInput:GetWorldPosition():Get()
	for i=1, 12 do
		local shell=SpawnPrefab("singingshell_large")
		shell.Transform:SetPosition(x + i*2, 0, z)
		shell.components.cyclable:SetStep(i)
		local shell=SpawnPrefab("singingshell_medium")
		shell.Transform:SetPosition(x + i*2, 0, z + 6)
		shell.components.cyclable:SetStep(i)
		local shell=SpawnPrefab("singingshell_small")
		shell.Transform:SetPosition(x + i*2, 0, z + 12)
		shell.components.cyclable:SetStep(i)
	end
end


function d_fish(swim, r,g,b)
	local x, y, z = TheInput:GetWorldPosition():Get()

	local fish
	fish = c_spawn "oceanfish_medium_4"
	if not swim then
		fish:SetBrain(nil)
	end
	fish.Transform:SetPosition(x, y, z)
	fish:RemoveTag("NOCLICK")

	fish = c_spawn "oceanfish_medium_3"
	if not swim then
		fish:SetBrain(nil)
	end
	fish.Transform:SetPosition(x+2, y, z)
	fish:RemoveTag("NOCLICK")

	fish = c_spawn "oceanfish_medium_8"
	if not swim then
		fish:SetBrain(nil)
	end
	fish.Transform:SetPosition(x, y, z+2)
	fish:RemoveTag("NOCLICK")


	fish = c_spawn "oceanfish_medium_3"
	if not swim then
		fish:SetBrain(nil)
	end
	fish.Transform:SetPosition(x+2, y, z+2)
	fish:RemoveTag("NOCLICK")
	fish.AnimState:SetAddColour((r or 0)/255, (g or 5)/255, (b or 5)/255, 0)

end

function d_farmplants(grow_stage, oversized)
	local items = {}
	for k, v in pairs(require("prefabs/farm_plant_defs").PLANT_DEFS) do
		if v.product_oversized ~= nil then
			table.insert(items, v.prefab)
		end
	end

	d_spawnlist(items, 2.5,
		function(inst)
			if grow_stage ~= nil then
				for i = 1, grow_stage do
					inst:DoTaskInTime((i-1) * 1 + math.random() * 0.5, function()
							inst.components.growable:DoGrowth()
					end)
				end
			end

            if oversized then
                inst.force_oversized = true
            end
		end)
end
function d_plant(plant, num_wide, grow_stage, spacing)
	spacing = spacing or 1.25

	local pt = ConsoleWorldPosition()
	pt.x = pt.x - num_wide * 0.5 * spacing
	pt.z = pt.z - num_wide * 0.5 * spacing

	for y = 0, num_wide-1 do
		for x = 0, num_wide-1 do
			local inst = SpawnPrefab(plant)
			if inst ~= nil then
				inst.Transform:SetPosition((pt + Vector3(x*spacing, 0, y*spacing)):Get())
				if grow_stage ~= nil then
					for k = 1, grow_stage do
						inst:DoTaskInTime(0.1 * k, function()
							inst.components.growable:DoGrowth()
						end)
					end
				end
			end
		end
	end

end

function d_seeds()
	local items = {}
	for k, v in pairs(require("prefabs/farm_plant_defs").PLANT_DEFS) do
		if v.product_oversized ~= nil then
			table.insert(items, v.seed)
		end
	end
	d_spawnlist(items, 2)
end

function d_fertilizers()
	d_spawnlist(require("prefabs/fertilizer_nutrient_defs").SORTED_FERTILIZERS, 2)
end

function d_oversized()
	local items = {}
	for k, v in pairs(require("prefabs/farm_plant_defs").PLANT_DEFS) do
		if v.product_oversized ~= nil then
			table.insert(items, v.product_oversized)
			end
		end
	d_spawnlist(items, 3)
end

function d_startmoonstorm()
	local pt = ConsoleWorldPosition()
	TheWorld.components.moonstormmanager:StartMoonstorm(TheWorld.Map:GetNodeIdAtPoint(pt.x, pt.y, pt.z))
end

function d_stopmoonstorm()
	TheWorld.components.moonstormmanager:StopCurrentMoonstorm()
end

function d_moonaltars()
	local offset = 7
	local pos = TheInput:GetWorldPosition()
	local altar

	altar = SpawnPrefab("moon_altar")
	altar.Transform:SetPosition(pos.x, 0, pos.z - offset)
	altar:set_stage_fn(2)

	SpawnPrefab("moon_altar_idol").Transform:SetPosition(pos.x, 0, pos.z - offset - 2)

	altar = SpawnPrefab("moon_altar_astral")
	altar.Transform:SetPosition(pos.x - offset, 0, pos.z + offset / 3)
	altar:set_stage_fn(2)

	altar = SpawnPrefab("moon_altar_cosmic")
	altar.Transform:SetPosition(pos.x + offset, 0, pos.z + offset / 3)
end

function d_cookbook()
	TheCookbook.save_enabled = false

	local cooking = require("cooking")
	for cat, cookbook_recipes in pairs(cooking.cookbook_recipes) do
		for prefab, recipe_def in pairs(cookbook_recipes) do
			TheCookbook:LearnFoodStats(prefab)
			TheCookbook:AddRecipe(prefab, {"meat", "meat", "meat", "meat"})
			TheCookbook:AddRecipe(prefab, {"twigs", "berries", "ice", "meat"})
		end
	end
end

function d_statues(material)
	local mats =
	{
		"marble",
		"stone",
		"moonglass",
	}

	local items = {
		"pawn",
		"rook",
		"knight",
		"bishop",
		"muse",
		"formal",
		"hornucopia",
		"pipe",
		"deerclops",
		"bearger",
		"moosegoose",
		"dragonfly",
		"clayhound",
		"claywarg",
		"butterfly",
		"anchor",
		"moon",
		"carrat",
		"beefalo",
		"crabking",
		"malbatross",
		"toadstool",
		"stalker",
		"klaus",
		"beequeen",
		"antlion",
		"minotaur",
		"guardianphase3",
        "eyeofterror",
        "twinsofterror",
        "kitcoon",
        "catcoon",
	}

	local material = (type(material) == "string" and table.contains(mats, material)) and material
					or type(material) == "number" and mats[material]
					or "marble"

	for i, v in ipairs(items) do
		items[i] = "chesspiece_".. v .."_" .. (material or "marble")
	end
	d_spawnlist(items, 5)
end

function d_craftingstations()
	local prefabs = {}
	for k, _ in pairs(PROTOTYPER_DEFS) do
		table.insert(prefabs, k)
	end
	d_spawnlist(prefabs, 6)
end

function d_removeentitywithnetworkid(networkid, x, y, z)
    local ents = TheSim:FindEntities(x,y,z, 1)
    for i, ent in ipairs(ents) do
        if ent and ent.Network and ent.Network:GetNetworkID() == networkid then
            c_remove(ent)
            return
        end
    end
end


function d_recipecards()
	local items = {}

	local cards = require("cooking").recipe_cards
	for _, card in ipairs(cards) do
		table.insert(items, {"cookingrecipecard", 1, function(inst)
			    inst.recipe_name = card.recipe_name
				inst.cooker_name = card.cooker_name
				inst.components.named:SetName(subfmt(STRINGS.NAMES.COOKINGRECIPECARD, { item = STRINGS.NAMES[string.upper(card.recipe_name)] or card.recipe_name }))
			end}
		)
	end

	d_spawnlist(items, 2)
end

function d_spawnfilelist(filename, spacing)
-- the file will need to be located in: \Documents\Klei\DoNotStarveTogether\<steam id>\client_save
-- the fileformat is one prefab per line

	local prefabs = {}

	TheSim:GetPersistentString(filename, function(success, str)
        if success and str ~= nil and #str > 0 then
			for prefab in str:gmatch("[^\r\n]+") do
				table.insert(prefabs, prefab)
			end
		else
			print("d_spawnfilelist failed:", filename, str, success)
		end
	end)

	d_spawnlist(prefabs, spacing)
end

function d_spawnallhats()
	return d_spawnlist(ALL_HAT_PREFAB_NAMES)
end

local function spawn_mannequin_and_equip_item(item)
	local ix, iy, iz = item.Transform:GetWorldPosition()
	local stand = SpawnPrefab("sewing_mannequin")
	stand.Transform:SetPosition(ix, iy, iz)
	stand.components.inventory:Equip(item)
end

function d_spawnallhats_onstands()
    local all_hats = {"slurper"}
    for i = 1, #ALL_HAT_PREFAB_NAMES do
        table.insert(all_hats, ALL_HAT_PREFAB_NAMES[i])
    end
	d_spawnlist(all_hats, 3.5, spawn_mannequin_and_equip_item)
end

function d_spawnallarmor_onstands()
	local all_armor =
	{
		"amulet",
		"blueamulet",
		"purpleamulet",
		"orangeamulet",
		"greenamulet",
		"yellowamulet",
		"armor_bramble",
		"armordragonfly",
		"armorgrass",
		"armormarble",
		"armorruins",
		"armor_sanity",
		"armorskeleton",
		"armorslurper",
		"armorsnurtleshell",
		"armorwood",
		"backpack",
		"balloonvest",
		"beargervest",
		"candybag",
		"carnival_vest_a",
		"carnival_vest_b",
		"carnival_vest_c",
		"costume_doll_body",
        "costume_queen_body",
        "costume_king_body",
        "costume_blacksmith_body",
        "costume_mirror_body",
        "costume_tree_body",
        "costume_fool_body",
		"hawaiianshirt",
		"icepack",
		"krampus_sack",
		"onemanband",
		"piggyback",
		"potatosack",
		"raincoat",
		"reflectivevest",
		"seedpouch",
		"spicepack",
		"sweatervest",
		"trunkvest_summer",
		"trunkvest_winter",
	}

	return d_spawnlist(all_armor, 3.5, spawn_mannequin_and_equip_item)
end

function d_spawnallhandequipment_onstands()
    local all_hand_equipment =
    {
        "multitool_axe_pickaxe",
        "axe",
        "goldenaxe",
        "balloon",
        "balloonparty",
        "balloonspeed",
        "batbat",
        "bernie_inactive",
        "blowdart_sleep",
        "blowdart_fire",
        "blowdart_pipe",
        "blowdart_yellow",
        "blowdart_walrus",
        "boomerang",
        "brush",
        "bugnet",
        "bullkelp_root",
        "cane",
        "carnivalgame_feedchicks_food",
        "chum",
        "compass",
        "cutless",
        "diviningrod",
        "dumbbell",
        "dumbbell_golden",
        "dumbbell_marble",
        "dumbbell_gem",
        "farm_hoe",
        "golden_farm_hoe",
        "fence_rotator",
        "firepen",
        "fishingnet",
        "fishingrod",
        "glasscutter",
        "gnarwail_horn",
        "hambat",
        "hammer",
        "lighter",
        "lucy",
        "messagebottle_throwable",
        "minifan",
        "lantern",
        "nightstick",
        "nightsword",
        "oar",
        "oar_driftwood",
        "oar_monkey",
        "malbatross_beak",
        "oceanfishingrod",
        "pickaxe",
        "goldenpickaxe",
        "pitchfork",
        "pocketwatch_weapon",
        "propsign",
        "redlantern",
        "reskin_tool",
        "ruins_bat",
        "saddlehorn",
        "shieldofterror",
        "shovel",
        "goldenshovel",
        "sleepbomb",
        "slingshot",
        "spear_wathgrithr",
        "spear",
        "staff_tornado",
        "icestaff",
        "firestaff",
        "telestaff",
        "orangestaff",
        "greenstaff",
        "yellowstaff",
        "opalstaff",
        "tentaclespike",
        "thurible",
        "torch",
        "trident",
        "umbrella",
        "grass_umbrella",
        "wateringcan",
        "premiumwateringcan",
        "waterplant_bomb",
        "waterballoon",
        "whip",
    }

	return d_spawnlist(all_hand_equipment, 3.5, spawn_mannequin_and_equip_item)
end

function d_allpillows()
    local all_pillow_equipment = {}
    for material in pairs(require("prefabs/pillow_defs")) do
        table.insert(all_pillow_equipment, "handpillow_"..material)
        table.insert(all_pillow_equipment, "bodypillow_"..material)
    end

    d_spawnlist(all_pillow_equipment, 3.5)
end

function d_allpillows_onstands()
    local all_pillow_equipment = {}
    for material in pairs(require("prefabs/pillow_defs")) do
        table.insert(all_pillow_equipment, "handpillow_"..material)
        table.insert(all_pillow_equipment, "bodypillow_"..material)
    end

    d_spawnlist(all_pillow_equipment, 3.5, spawn_mannequin_and_equip_item)
end

function d_spawnequipment_onstand(...)
	if arg == nil or #arg == 0 then return end

	local stand = SpawnPrefab("sewing_mannequin")
	stand.Transform:SetPosition(ConsoleWorldPosition():Get())

	for _, item in ipairs(arg) do
		stand.components.inventory:Equip(SpawnPrefab(item))
	end
end

--@V2C #TODO: #DELETEME
function d_daywalker(chain)
	local daywalker = c_spawn("daywalker")
	local x, y, z = daywalker.Transform:GetWorldPosition()
	local radius = 6
	local num = 3
	for i = 1, num do
		local theta = i * TWOPI / num + PI * 3 / 4
		local pillar = c_spawn("daywalker_pillar")
		pillar.Transform:SetPosition(
			x + math.cos(theta) * radius,
			0,
			z - math.sin(theta) * radius
		)
		if chain then
			pillar:SetPrisoner(daywalker)
		end
	end

	c_select(daywalker)
end

function d_moonplant()
    if c_sel() then
        TheWorld.components.lunarthrall_plantspawner:SpawnPlant(c_sel())
    end
end

function d_punchingbags()
    local punchingbag_list = {"punchingbag", "punchingbag_lunar", "punchingbag_shadow"}
    d_spawnlist(punchingbag_list, 3.0)
end

function d_skilltreestats()
    local skilltreedata_all = require("prefabs/skilltree_defs")
    local SKILLTREE_METAINFO = skilltreedata_all.SKILLTREE_METAINFO
    local tosort = {}
    for prefab, data in pairs(SKILLTREE_METAINFO) do
        table.insert(tosort, {
            prefab = prefab,
            count = data.TOTAL_SKILLS_COUNT,
            locks = data.TOTAL_LOCKS,
        })
    end
    table.sort(tosort, function(a, b)
        if a.count == b.count then
            return a.prefab < b.prefab
        end
        return a.count < b.count
    end)
    for _, v in ipairs(tosort) do
        print(string.format("%16s, Skill count: %2d, Locks count: %2d", v.prefab, v.count, v.locks))
    end
end

local skiplist = {}
skiplist["blossom_hit_fx"] = true
skiplist["quagmire_parkspike"] = true
skiplist["quagmire_spotspice_shrub"] = true
skiplist["lavaarena_elemental"] = true
skiplist["lavaarena"] = true
skiplist["fireball_hit_fx"] = true
skiplist["quagmire_coin_fx"] = true
skiplist["lavaarena_spectator"] = true
skiplist["global"] = true
skiplist["audio_test_prefab"] = true
skiplist["peghook_hitfx"] = true
skiplist["quagmire_coin4"] = true
skiplist["quagmire_food"] = true
skiplist["lavaarena_boarlord"] = true
skiplist["quagmire"] = true
skiplist["world"] = true
skiplist["shard_network"] = true
skiplist["cave_network"] = true
skiplist["cave"] = true
skiplist["gooball_hit_fx"] = true
skiplist["forest_network"] = true
skiplist["peghook_splashfx"] = true
skiplist["quagmire_network"] = true
skiplist["lavaarena_network"] = true
skiplist["quagmire_mushroomstump"] = true
skiplist["forest"] = true
skiplist["quagmire_parkspike_short"] = true
skiplist["reticulearc"] = true
skiplist["reticuleline"] = true
skiplist["reticulelong"] = true
skiplist["reticuleaoe"] = true
skiplist["reticule"] = true

function d_dumpCreatureTXT()

    local f = io.open("creatures.txt", "w")
    local total = 0
    local str = ""
    if f then
       --"PREFAB","NAME", "HEALTH", "DAMAGE"
       str = str .. string.format("%s;%s;%s;%s\n", "PREFAB","NAME", "HEALTH", "DAMAGE")
        for i,data in pairs(Prefabs)do
            print("=====>",i)
           -- dumptable(data,1,1)
            if not data.base_prefab and not skiplist[i] then -- not a skin
                local t = SpawnPrefab(i)
                if t and t.components.health then
                --if t and (t:HasTag("smallcreature") or t:HasTag("monster") or t:HasTag("animal")) then

                    local name = t.name or "---"
                    local health = t.components.health and t.components.health.maxhealth or 0
                    local damage = t.components.combat and t.components.combat.defaultdamage or 0

                    str = str .. string.format("%s;%s;%s;%s\n", i,name, tostring(health), tostring(damage))
                end
                t:Remove()
                total = total + 1
            else
                print("Skipping")
            end
        end

        f:write(str)
    end
end
function d_dumpItemsTXT()

    local f = io.open("items.txt", "w")
    local total = 0
    local str = ""
    if f then
        for i,data in pairs(Prefabs)do
            if not data.base_prefab and not skiplist[i] then -- not a skin
                local t = SpawnPrefab(i)
                if t and t.components.inventoryitem then
                    str = str..'["'..t.prefab..'"]=true,\n'
                end
                t:Remove()
            end
        end
        --[[
        str = str .. string.format("%s;%s;%s;%s;%s;%s;%s;%s;%s;%s;%s\n","PREFAB","NAME","STACKSIZE","DURABILITY","SPOILTIME","FOOD-HEALTH","FOOD-HUNGER","FOOD-SANITY","DAMAGE","PLANAR DAMAGE","ARMOR-%","ARMOR-HEALTH")
        for i,data in pairs(Prefabs)do
            print("=====>",i)
           -- dumptable(data,1,1)
            if not data.base_prefab and not skiplist[i] then -- not a skin
                local t = SpawnPrefab(i)
                if t and t.components.inventoryitem then
                --if t and (t:HasTag("smallcreature") or t:HasTag("monster") or t:HasTag("animal")) then

                    local name = t.name or "---"
                    local stack = t.components.stackable and t.components.stackable.maxsize or 1
                    local durability = t.components.finiteuses and t.components.finiteuses.total or 0
                    local spoiltime = t.components.perishable and t.components.perishable.perishtime or 0

                    local food_health = t.components.edible and t.components.edible.healthvalue or "-"
                    local food_hunger = t.components.edible and t.components.edible.hungervalue or "-"
                    local food_sanity = t.components.edible and t.components.edible.sanityvalue or "-"

                    local weapondamage = t.components.weapon and t.components.weapon.damage or "-"
                    local planardamage = t.components.planardamage and t.components.planardamage.basedamage or "-"
                    local absorb_percent = t.components.armor and t.components.armor.absorb_percent or "-"
                    local condition =    t.components.armor and t.components.armor.condition or "-"

                    str = str .. string.format("%s;%s;%s;%s;%s;%s;%s;%s;%s;%s;%s\n", i,name, tostring(stack), tostring(durability), tostring(spoiltime),
                        tostring(food_health), tostring(food_hunger), tostring(food_sanity),
                        tostring(weapondamage), tostring(planardamage), tostring(absorb_percent), tostring(condition)
                        )
                end
                t:Remove()
                total = total + 1
            else
                print("Skipping")
            end
        end
    ]]
        f:write(str)
    end
end

function d_structuresTXT()

    local f = io.open("structures.txt", "w")
    local total = 0
    local str = ""
    if f then
        str = str .. string.format("%s;%s\n","PREFAB","NAME")
        for i,data in pairs(Prefabs)do
            print("=====>",i)
           -- dumptable(data,1,1)
            if not data.base_prefab and not skiplist[i] then -- not a skin
                local t = SpawnPrefab(i)
                if t and not t.components.inventoryitem and not t.components.locomotor and not t:HasTag("fx") then

                --if t and (t:HasTag("smallcreature") or t:HasTag("monster") or t:HasTag("animal")) then

                    local name = t.name or "---"

                    str = str .. string.format("%s;%s\n", i,name)
                end
                t:Remove()
                total = total + 1
            else
                print("Skipping")
            end
        end

        f:write(str)
    end
end

--------------------------------------------------------------------------------------------------------------------

local RECIPE_BUILDER_TAG_LOOKUP = {
    balloonomancer = "wes",
    basicengineer = "winona",
    portableengineer = "winona",
    battlesinger = "wathgrithr",
    bookbuilder = "wickerbottom",
    clockmaker = "wanda",
    elixirbrewer = "wendy",
    ghostlyfriend = "wendy",
    handyperson = "winona",
    masterchef = "warly",
    merm_builder = "wurt",
    pebblemaker = "walter",
    pinetreepioneer = "walter",
    plantkin = "wormwood",
    professionalchef = "warly",
    pyromaniac = "willow",
    shadowmagic = "waxwell",
    spiderwhisperer = "webber",
    strongman = "wolfgang",
    upgrademoduleowner = "wx78",
    valkyrie = "wathgrithr",
    werehuman = "woodie",
}

-- key: string
-- value: string, number, boolean or string array (does not work for map-type tables or arrays of non-strings).
local function Scrapbook_AddInfo(tbl, key, value)
    if value == nil then return end

    assert( checkstring(key), string.format("Parameter [key] must be of type string, and it's [ %s ].", type(key)) )

    if type(value) == "table" then
        value = string.format('{"%s"}', table.concat(value, '", "'))
    end

    local add_quotes = checkstring(value) and value:sub(1, 1) ~= "{"

    table.insert(tbl, string.format('%s=%s', key, add_quotes and '"'..value..'"' or tostring(value)))
end

local function Scrapbook_WriteToFile(buffer)
    local str = "\n-- AUTOGENERATED FROM d_createscrapbookdata()   < debugcommands.lua >\n\nreturn {\n%s\n}\n"
    local entries = {}

    for i, prefab, data in sorted_pairs(buffer) do
        table.insert(entries, string.format('    %s = {%s},', prefab, table.concat(data, ", ")))
    end

    local f = io.open("scripts/screens/redux/scrapbookdata.lua", "w")

    if f ~= nil then
        f:write(string.format(str, table.concat(entries, "\n")))
        f:close()
    end
end

local function Scrapbook_IsOnCraftingFilter(filter, entry)
    return table.contains(CRAFTING_FILTERS[string.upper(filter)].recipes, entry)
end

local IS_A_DRONE =
{
    wx78_scanner = true,
    wx78_scanner_item = true,
    wx78_drone_scout = true,
    wx78_drone_delivery = true,
    wx78_drone_delivery_small = true,
    wx78_drone_zap = true,
    wx78_drone_zap_remote = true,
    wx78_shadowdrone_debuffer = true,
    wx78_shadowdrone_harvester = true,
    wagdrone_rolling = true,
    wagdrone_flying = true,
}

local function Scrapbook_DefineSubCategory(t)
    local subcat = nil

    local foodtype = t.components.edible ~= nil and t.components.edible.foodtype or nil

	if t.scrapbook_subcat then
		subcat = t.scrapbook_subcat
	elseif t:HasOneOfTags({ "wall", "wallbuilder" }) then
        subcat = "wall"
    elseif t.scrapbook_specialinfo == "COSTUME" then
        subcat = "costume"
    elseif t.scrapbook_specialinfo == "WINTERSFEASTCOOKEDFOODS" then
        subcat = "wintersfeastfood"
    elseif t:HasTag("smallepic") then
        subcat = "smallepic"
    elseif t:HasTag("haunted") then
        subcat = "hauntedtoy"
    elseif t:HasTag("singingshell") then
        subcat = "shell"
    elseif t:HasAnyTag("bird", "buzzard", "tallbird", "teenbird", "smallbird", "malbatross", "moose", "mossling", "penguin") or t.prefab == "perd" then
        subcat = "bird"
    elseif t:HasAnyTag("pig", "pigtype") and not t:HasTag("manrabbit") then
        subcat = "pig"
    elseif t:HasTag("merm") then
        subcat = "merm"
    elseif t:HasAnyTag("hound", "warg") then
        subcat = "hound"
    elseif t:HasTag("chess") then
        subcat = "clockwork"
    elseif t:HasTag("oceanfish") then
        subcat = "oceanfish"
    elseif t:HasTag("wagstafftool") then
        subcat = "wagstafftool"
    elseif t:HasAnyTag("trap", "mine") then
        subcat = "trap"
    elseif t:HasTag("pocketwatch") then
        subcat = "pocketwatch"
    elseif t:HasTag("groundtile") then
        subcat = "turf"
    elseif t:HasTag("backpack") then
        subcat = "backpack"
    elseif t.components.upgrademodule then -- has to be above container
        subcat = "upgrademodule"
    elseif IS_A_DRONE[t.prefab] then
        subcat = "drone"
    elseif t:HasTag("chest") or Scrapbook_IsOnCraftingFilter("CONTAINERS", t.prefab) then
        subcat = "container"
    elseif t:HasTag("battlesong") then
        subcat = "battlesong"
    elseif t:HasTag("ghostlyelixir") then
        subcat = "elixer"
    elseif t:HasTag("farm_plant") then
        subcat = "farmplant"
	elseif t.components.tool then
        subcat = "tool"
	elseif t.components.weapon then
        subcat = "weapon"
    elseif t:HasTag("spidermutator") then
        subcat = "mutator"
    elseif t:HasTag("slingshotammo") then
        subcat = "slingshotammo"
    elseif t.slingshot_slot ~= nil then
        subcat = "slingshotpart"
    elseif foodtype ~= nil and
        foodtype ~= FOODTYPE.GENERIC and foodtype ~= FOODTYPE.GOODIES and foodtype ~= FOODTYPE.MEAT and
        foodtype ~= FOODTYPE.VEGGIE and foodtype ~= FOODTYPE.HORRIBLE and foodtype ~= FOODTYPE.INSECT and
        foodtype ~= FOODTYPE.SEEDS and foodtype ~= FOODTYPE.RAW and foodtype ~= FOODTYPE.BERRY
    then
        subcat = "element"
    elseif t.components.armor or t.prefab == "armorskeleton" then
        subcat = "armor"
    elseif t.pieceid then
        subcat = "statue"
    elseif t.components.equippable and t.components.equippable.equipslot == EQUIPSLOTS.BODY and not t:HasTag("heavy") then
        subcat = "clothing"
    elseif t:HasTag("hat") then
        subcat = "hat"
    elseif t.components.oceanfishingtackle then
        subcat = "tackle"
    elseif t.components.prototyper and t.sg == nil then
        subcat = "craftingstation"
    elseif t:HasAnyTag("brightmare", "brightmare_gestalt", "brightmareboss") then
        subcat = "gestalt"
	elseif t:HasAnyTag("shadow", "shadowminion", "shadowchesspiece", "stalker", "stalkerminion", "shadowthrall", "shadowhand", "shadowboss") then
        subcat = "shadow"
    elseif t:HasTag("book") then
        subcat = "book"
    elseif t:HasTag("winter_ornament") then
        subcat = "ornament"
    elseif string.find(t.prefab, "trinket") then
        subcat = "trinket"
    elseif t:HasTag("halloween_ornament") then
        subcat = "halloweenornament"
    elseif t:HasTag("spider") then
        subcat = "spider"
    elseif t:HasTag("insect") then
        subcat = "insect"
    elseif (t:HasTag("tree") or table.contains({"cave_banana_tree"}, t.prefab)) and not t:HasOneOfTags({ "monster", "leif" }) then
        subcat = "tree"
    elseif (t.prefab:find("atrium_")) and not table.contains({"atrium_key"}, t.prefab) then
        subcat = "atrium"
    elseif Scrapbook_IsOnCraftingFilter("RIDING", t.prefab) or t.components.saddler or t:HasTag("bell") then
        subcat = "riding"
    elseif Scrapbook_IsOnCraftingFilter("SEAFARING", t.prefab) or
           Scrapbook_IsOnCraftingFilter("SEAFARING", t.prefab.."_item") or
           Scrapbook_IsOnCraftingFilter("SEAFARING", t.prefab.."_kit")
    then
        subcat = "seafaring" -- Keep it low priority!
    elseif t:HasTag("structure") then
        subcat = "structure" -- Keep it low priority!
    end

    if subcat ~= nil and not STRINGS.SCRAPBOOK.SUBCATS[string.upper(subcat)] then
        print(string.format("[!!!!]  Sub-category [ %s ] isn't defined in STRINGS.SCRAPBOOK.SUBCATS!", subcat))
    end

    return subcat
end

local SCRAPBOOK_NAME_LOOKUP =
{
    mooseegg = "mooseegg1",
    moose = "moose1",
    ruins_chair = "relic",
    archive_switch_base = "archive_switch",
    chessjunk1 = "chessjunk1",
    chessjunk2 = "chessjunk1",
    chessjunk3 = "chessjunk1",

    sketch = "sketch_scrapbook",
    tacklesketch = "tacklesketch_scrapbook",
    cookingrecipecard = "cookingrecipecard_scrapbook",

	snowman = "snowball_large",
    gingerdeadpig = "gingerbreadpig",
}

local function Scrapbook_DefineName(t)
    local name = t.scrapbook_prefab or SCRAPBOOK_NAME_LOOKUP[t.prefab] or (t:HasTag("farm_plant") and t.prefab) or t.nameoverride or t.prefab

    if not STRINGS.NAMES[string.upper(name)] then
        print(string.format("[!!!!]  Name [ %s ] isn't defined in STRINGS.NAMES!", name))
    end

    return name
end

local function Scrapbook_DefineType(t, entry)
    local thingtype = "thing"

    local foodtype = t.components.edible ~= nil and t.components.edible.foodtype or nil

    if t.components.pointofinterest then
        thingtype = "POI"

    elseif t.scrapbook_thingtype then
        thingtype = t.scrapbook_thingtype

    elseif t:HasTag("oceanfish") then
        thingtype = "creature"

    elseif foodtype ~= nil and (
        foodtype == FOODTYPE.GENERIC or foodtype == FOODTYPE.GOODIES or foodtype == FOODTYPE.MEAT or
        foodtype == FOODTYPE.VEGGIE or foodtype == FOODTYPE.HORRIBLE or foodtype == FOODTYPE.INSECT or
        foodtype == FOODTYPE.SEEDS or foodtype == FOODTYPE.RAW or foodtype == FOODTYPE.BERRY
    ) then
        thingtype = "food"

    elseif t:HasOneOfTags({"epic", "crabking"}) or t.prefab == "shadow_rook" or t.prefab == "shadow_bishop" or t.prefab == "shadow_knight" then
        thingtype = "giant"

    elseif t.prefab == "pumpkin_lantern" or t.prefab == "eyeturret" then
        thingtype = "thing"

    elseif t.prefab == "fused_shadeling_bomb" or
        t.prefab == "smallghost" or
        t.prefab == "wobybig" or
        t.prefab == "stagehand" or
        t.prefab == "wagdrone_flying"
    then
        thingtype = "creature"

    elseif t:HasTag("NPCcanaggro") or (
        t.components.health ~= nil and
        t.sg ~= nil and
        not t:HasOneOfTags({ "structure", "boatbumper", "boat", "wall", "fence" })
    ) then
        thingtype = "creature"

    elseif t.components.inventoryitem and (not t.components.health or t.components.equippable) then
        thingtype = "item"
    end

    if not table.contains(SCRAPBOOK_CATS, thingtype) then
        print(string.format("[!!!!]  Thing type [ %s ] isn't defined in SCRAPBOOK_CATS!", thingtype))
    end

    return thingtype
end

local function Scrapbook_DefineAnimation(t)
    local anim = nil

    if t.scrapbook_anim then
        anim = t.scrapbook_anim
    elseif t:HasTag("campfire") and t.prefab ~= "cotl_tabernacle_level3" then
        anim = "scrapbook"
    elseif t.AnimState:IsCurrentAnimation("idle_dead") then
        anim = "idle_dead"
    elseif t.AnimState:IsCurrentAnimation("idle_cooked") then
        anim = "idle_cooked"
    elseif t.prefab == "shadow_forge_kit" then
        anim = "kit"
    elseif t.prefab == "lunar_forge_kit" then
        anim = "kit"
    elseif t:HasTag("tree") and not t:HasAnyTag("ancienttree", "rock_tree") and not table.contains({"livingtree", "marsh_tree", "oceantree", "driftwood_tall", "driftwood_small1", "mushtree_tall_webbed"}, t.prefab) then
        anim = "idle_tall"
    elseif t.winter_ornamentid and t:HasTag("lightbattery") then
        anim = t.winter_ornamentid .. "_on"
    elseif t.winter_ornamentid then
        anim = t.winter_ornamentid
    elseif t.prefab == "dug_bananabush" then
        anim = "idle_big"
    elseif t:HasTag("battlesong") then
        anim = t.prefab
    elseif t.prefab == "abigail_flower" then
        anim = "level3_loop"
    elseif t.AnimState:IsCurrentAnimation("f1") or
        t.AnimState:IsCurrentAnimation("f2") or
        t.AnimState:IsCurrentAnimation("f3") then
        anim = "f1"
    elseif t.AnimState:IsCurrentAnimation("rotten") then
        anim = "rotten"
    elseif t.AnimState:IsCurrentAnimation("pack_loop") then
        anim = "pack_loop"
    elseif t.AnimState:IsCurrentAnimation("idle_loop") then
        anim = "idle_loop"
    elseif t.AnimState:IsCurrentAnimation("idle_med") or t.AnimState:IsCurrentAnimation("idle_tall") or t.AnimState:IsCurrentAnimation("idle_short") then
        anim = "idle_med"
    elseif t.AnimState:IsCurrentAnimation("idle_sit") then
        anim = "idle_sit"
    elseif t.prefab == "squid" or t.prefab == "lightcrab" then
        anim = "idle"
    elseif t.AnimState:IsCurrentAnimation("idle1") or
        t.AnimState:IsCurrentAnimation("idle2") or
        t.AnimState:IsCurrentAnimation("idle3") or
        t.AnimState:IsCurrentAnimation("idle4") or
        t.AnimState:IsCurrentAnimation("idle5") or
        t.AnimState:IsCurrentAnimation("idle6") or
        t.AnimState:IsCurrentAnimation("idle7") or
        t.AnimState:IsCurrentAnimation("idle8") or
        t.AnimState:IsCurrentAnimation("idle9") or
        t.AnimState:IsCurrentAnimation("idle10") then
        anim = "idle1"
    elseif t.AnimState:IsCurrentAnimation("cooked") then
        anim = "cooked"
    elseif t.AnimState:IsCurrentAnimation("fly_loop") then
        anim = "fly_loop"
    elseif t.AnimState:IsCurrentAnimation("anim") then
        anim = "anim"
    elseif t.sg and t.sg:HasState("idle") then
        anim = "idle"
    end

    if not anim then
        local bank = nil
        -- AnimState:GetHistoryData is an unreliable function that should only
        -- be used in dev environments. DO NOT use it in the game code.
        bank, anim = t.AnimState:GetHistoryData()
    end

    return anim
end

local function Scrapbook_GetSanityAura(inst)
    local sanity = inst.components.sanityaura.aura

    if inst.components.sanityaura.aurafn then
        sanity = inst.components.sanityaura.aurafn(inst, ThePlayer)
    end

    return sanity ~= 0 and sanity or nil
end

local function Scrapbook_GetSkillOwner(skill)
    local skilldefs = require("prefabs/skilltree_defs").SKILLTREE_DEFS

    for character, skills in pairs(skilldefs) do
        for name, def in pairs(skills) do
            if skill == name then
                return character
            end
        end
    end
end

--[[
    Manual information available to insert into prefabs:

        scrapbook_adddeps: Add dependencies (string array).
        scrapbook_anim: Anim to play (string).
        scrapbook_animoffsetx: Image position X offset (number).
        scrapbook_animoffsety: Image position Y offset (number).
        scrapbook_animoffsetbgx: Image background position X offset (number).
        scrapbook_animoffsetbgy: Image background position Y offset (number).
        scrapbook_bb_x_extra: Image background extra X space (number).
        scrapbook_bb_y_extra: Image background extra Y space (number).
        scrapbook_animpercent: Animation percent (number).
        scrapbook_areadamage: Area damage (number).
        scrapbook_bank: Overrides bank (string).
        scrapbook_build: Overrides build (string).
        scrapbook_overridebuild: Build override (string) or table of strings.
        scrapbook_damage: Damage, for creatures (number, string or array with 2 numbers (value range)).
        scrapbook_deps: Overrides default prefab dependencies (string array).
        scrapbook_fueled_max: Overrides components.fueled.maxfuel (number).
        scrapbook_healthvalue: Health food value (number).
        scrapbook_hide: Layers to hide (string array).
        scrapbook_hidehealth: Hide health data (boolean).
        scrapbook_hidesymbol: Symbols to hide (string array).
        scrapbook_hungervalue: Hunger food value (number).
        scrapbook_maxhealth: Override health data (number, string or array with 2 numbers (value range)).
        scrapbook_nodamage: Hide weapon data (damage, planar damage, range) (boolean).
        scrapbook_overridedata: String array or string arrays of symbol override (symbol, build, symbol_in_build).
        scrapbook_persishable: Overrides components.perishable.perishtime (number).
        scrapbook_planardamage: Planar damage, for creatures and weapons (number, string or array with 2 numbers (value range).
        scrapbook_prefab: Used by "prefab" and "name" entries (string).
        scrapbook_removedeps: Remove dependencies (string array).
        scrapbook_sanityaura: Sanity Aura (number).
        scrapbook_sanityvalue: Sanity food value (number).
        scrapbook_scale: Scale (number).
        scrapbook_specialinfo: Entry in STRINGS.SCRAPBOOK.SPECIALINFO (string).
		scrapbook_speechstatus: Overrides status used with speech description (string, number, or array).
        scrapbook_speechname: Entry in STRINGS.CHARACTERS.GENERIC.DESCRIBE (string).
        scrapbook_subcat: Sub-Category (string).
        scrapbook_tex: Icon texture (without .tex) (string).
        scrapbook_thingtype: Category (string).
        scrapbook_weapondamage: Damage, for weapons (number, string or array with 2 numbers (value range)).
        scrapbook_weaponrange: Hit range (number).
        scrapbook_workable: Overrides components.workable.action (action).
        scrapbook_alpha: AnimState alpha (number: 0-1).
        scrapbook_usepointfiltering: enable point filtering (bool)
        scrapbook_facing: Determines a facing (number: FACING_RIGHT, FACING_UPRIGHT...)
]]

local SCRAPBOOK_IGNORE_UNLOCKABILITY =
{
    worm_boss = true,
    worm_boss_shadow = true,
    wx78_backupbody_inventory = true,
}

local SKIP_SPECIALINFO_CHECK =
{
    WATERINGCAN = true,
    BUNDLEWRAP = true,
    MUSHROOMSPROUT = true,
    DUMBBELL = true,
    BUNDLE = true,
}

-- NOTES(DiogoW): There is no need to recreate this every time d_createscrapbookdata() is called.
-- Use d_printscrapbookrepairmaterialsdata() to update.
local REPAIR_MATERIAL_DATA =
{
    -- Repairers
    carrot = { "carrot" },
    dreadstone = { "wall_dreadstone_item", "dreadstone" },
    fossil = { "fossil_piece" },
    gears = { "wall_scrap_item", "wagpunk_bits", "gears" },
    gem = { "opalpreciousgem", "yellowgem", "redgem", "bluegem", "greengem", "purplegem", "orangegem" },
    hay = { "cutgrass", "wall_hay_item" },
    ice = { "ice" },
    kelp = { "boatpatch_kelp", "kelp" },
    moon_altar = { "moon_altar_icon", "moon_altar_crown", "moon_altar_seed", "moon_altar_glass", "moon_altar_idol", "moon_altar_ward" },
    moonrock = { "moonrockcrater", "wall_moonrock_item", "moonrocknugget" },
    nightmare = { "nightmarefuel", "horrorfuel" },
    salt = { "saltrock" },
    sculpture = { "sculpture_bishophead", "sculpture_rooknose", "sculpture_knighthead" },
    shell = { "slurtle_shellpieces" },
    stone = { "cutstone", "wall_stone_item", "rocks" },
    thulecite = { "thulecite_pieces", "thulecite", "wall_ruins_item" },
    vitae = { "mosquitosack" },
    wood = { "boatpatch", "treegrowthsolution", "wall_wood_item", "driftwood_log", "livinglog", "twigs", "log", "boards" },

    -- Repair Kits
    lunarplant = { "lunarplant_kit" },
    voidcloth = { "voidcloth_kit" },
    wagpunk_bits = { "wagpunkbits_kit" },

    -- Upgraders
    chest = { "chestupgrade_stacksize" },
    gravestone = { "petals" },
    mast = { "mastupgrade_lamp_item", "mastupgrade_lightningrod_item" },
    spear_lightning = { "moonstorm_static_item" },
    spider = { "silk" },
    waterplant = { "waterplant_planter" },
}

function d_printscrapbookrepairmaterialsdata()
    local repair_data = {}
    local forgerepair_data = {}
    local upgrader_data = {}

    for entry, _ in pairs(scrapbookprefabs) do
        local t = SpawnPrefab(entry)

        local material = t.components.repairer ~= nil and t.components.repairer.repairmaterial or nil

        if material ~= nil then
            repair_data[material] = repair_data[material] or {}

            table.insert(repair_data[material], t.scrapbook_prefab or entry)
        end

        local forge_material = t.components.forgerepair ~= nil and t.components.forgerepair.repairmaterial or nil

        if forge_material ~= nil then
            forgerepair_data[forge_material] = forgerepair_data[forge_material] or {}

            table.insert(forgerepair_data[forge_material], t.scrapbook_prefab or entry)
        end

        local upgradetype = t.components.upgrader ~= nil and t.components.upgrader.upgradetype or nil

        if upgradetype ~= nil then
            upgrader_data[upgradetype] = upgrader_data[upgradetype] or {}

            table.insert(upgrader_data[upgradetype], t.scrapbook_prefab or entry)
        end

        t:Remove()
    end

    local str = {}

    table.insert(str, "\n    -- Repairers")
    for _, material, prefabs in sorted_pairs(repair_data) do
        table.insert(str, string.format('    %s = { "%s" },', material, table.concat(prefabs, '", "')))
    end

    table.insert(str, "\n    -- Repair Kits")
    for _, material, prefabs in sorted_pairs(forgerepair_data) do
        table.insert(str, string.format('    %s = { "%s" },', material, table.concat(prefabs, '", "')))
    end

    table.insert(str, "\n    -- Upgraders")
    for _, type, prefabs in sorted_pairs(upgrader_data) do
        table.insert(str, string.format('    %s = { "%s" },', type, table.concat(prefabs, '", "')))
    end

    print("\n"..table.concat(str, "\n").."\n")
end

local prettyline = "\n_________________________________________\n"

local scrapbook_finiteuses_useamount_modifiers =
{
    "followerherder",
    "repellent",
    "bedazzler",
}

local TechTree = require("techtree")

local NOT_ALLOWED_RECIPE_TECH =
{
    [TechTree.Create(TECH.PERDOFFERING_THREE)] = true,
    [TechTree.Create(TECH.WARGOFFERING_THREE)] = true,
    [TechTree.Create(TECH.PIGOFFERING_THREE)] = true,
    [TechTree.Create(TECH.CARRATOFFERING_THREE)] = true,
    [TechTree.Create(TECH.BEEFOFFERING_THREE)] = true,
    [TechTree.Create(TECH.CATCOONOFFERING_THREE)] = true,
    [TechTree.Create(TECH.RABBITOFFERING_THREE)] = true,
    [TechTree.Create(TECH.DRAGONOFFERING_THREE)] = true,
    [TechTree.Create(TECH.SNAKEOFFERING_THREE)] = true,

    [TechTree.Create(TECH.YOTG)] = true,
    [TechTree.Create(TECH.YOTV)] = true,
    [TechTree.Create(TECH.YOTP)] = true,
    [TechTree.Create(TECH.YOTC)] = true,
    [TechTree.Create(TECH.YOTB)] = true,
    [TechTree.Create(TECH.YOT_CATCOON)] = true,
    [TechTree.Create(TECH.YOTR)] = true,
    [TechTree.Create(TECH.YOTD)] = true,
    [TechTree.Create(TECH.YOTS)] = true,
}

CREATING_SCRAPBOOK_DATA = nil
function d_createscrapbookdata(print_missing_icons)
    if not TheWorld.state.isautumn or TheWorld.state.israining then
        -- Force the season (many entities change the build/animation during certain seasons).
        TheWorld:PushEvent("ms_setseason", "autumn")

        -- Stop rain (many entities change the build/animation during rain).
        TheWorld:PushEvent("ms_forceprecipitation", false)

        -- Push events and then rerun the command!
        scheduler:ExecuteInTime(0.05, ExecuteConsoleCommand, nil, string.format("d_createscrapbookdata(%s)", tostring(print_missing_icons or "")))
        return
    end

	CREATING_SCRAPBOOK_DATA = true

    c_sethealth(1)
    c_setsanity(1)
    c_sethunger(1)
    c_settemperature(25)
    c_setmoisture(0)

    local _specialevent = WORLD_SPECIAL_EVENT
    WORLD_SPECIAL_EVENT = SPECIAL_EVENTS.NONE

    print(prettyline)
    print("SCRAPBOOK DATA - WARNINGS!\n")

    local icons_missing = {}
    local specialinfo_list = {}
    local scrapbookdata = {}
    local currententry = nil

    local AddInfo = function(...) Scrapbook_AddInfo(scrapbookdata[currententry], ...) end

    local exporter_data_helper = io.open("scripts/scrapbookdata_no_package.lua", "w")
    exporter_data_helper:write("-- AUTOGENERATED FROM d_createscrapbookdata()\n")
    exporter_data_helper:write("return {\n")

    for entry in pairs(scrapbookprefabs) do
        if scrapbookdata[entry] ~= nil then
            print(string.format("Duplicate scrapbook entry [ %s ] in scripts/scrapbook_prefabs.lua.", entry))
            return
        end

        currententry = entry
        scrapbookdata[entry] = {}

        local t = SpawnPrefab(entry)

        if t == nil then
            print(string.format("[!!!!]  Aborting data creation command! Entry [ %s ] is not a valid prefab!", entry))
            return
        end

        if t.AnimState == nil and (t.scrapbook_bank == nil or t.scrapbook_build == nil or t.scrapbook_anim == nil) then
            print(string.format("[!!!!]  Aborting data creation command! Entry [ %s ] doesn't have an AnimState component, or bank, build, and anim defined!", entry))
            return
        end

        if t:HasOneOfTags({"FX", "INLIMBO"}) and SCRAPBOOK_IGNORE_UNLOCKABILITY[t.prefab] == nil then
            print(string.format("[!!!!]  Prefab [ %s ] has one of these tags [ FX, INLIMBO ] and therefore cannot be unlocked by the scrapbook update function (UpdateScrapbook - player_common_extensions.lua)", entry))
        end

        t.Transform:SetRotation(90)

        ---------------------------------::   NAME   ::---------------------------------

        local name = Scrapbook_DefineName(t)

        ---------------------------------::   SUB-CATEGORIES   ::---------------------------------

        local subcat = Scrapbook_DefineSubCategory(t)

        ---------------------------------::   TYPE   ::---------------------------------

        local thingtype = Scrapbook_DefineType(t, entry)

        ---------------------------------::   ANIMATION   ::---------------------------------

        if t.sg and t.sg:HasState("idle") then
            t.sg:GoToState("idle")
        end

        local anim = Scrapbook_DefineAnimation(t)

        ---------------------------------::   TEX   ::---------------------------------

        local tex = (t.scrapbook_tex or (t.components.inventoryitem ~= nil and t.components.inventoryitem.imagename) or entry)..".tex"

        if thingtype == "item" or thingtype == "food" then
            if not GetInventoryItemAtlas(tex) then
                print(string.format("[!!!!]  Atlas for texture [ %s ] not found in inventoryimagesX!", tex))
            end
        else
            if not GetScrapbookIconAtlas(tex) then
                if print_missing_icons then
                    local file = t.scrapbook_build or t.AnimState:GetBuild()
                    local icon = t.scrapbook_tex or entry
                    local hide = t.scrapbook_hide ~= nil and table.concat(t.scrapbook_hide, '", "') or nil

                    table.insert(icons_missing, { icon=icon, file=file, anim=anim, hide=hide })
                else
                    print(string.format("[!!!!]  Atlas for texture [ %s ] not found in scrapbook_iconsX!", tex))
                end
            end
        end

        -- NOTES(JBK): The hash is redundant data and is only here to aid the exporter for backend services.
        -- So we will save it to a file that does not get loaded for the game.
        exporter_data_helper:write(string.format("[\"%s\"] = 0x%X,\n", entry, hash(entry)))

        AddInfo( "name", name )
        AddInfo( "tex", tex )
        AddInfo( "subcat", subcat )
        AddInfo( "type", thingtype )
        AddInfo( "prefab", t.scrapbook_prefab or entry )

        ---------------------------------::   SPEECHNAME   ::---------------------------------

        local speechname = t.scrapbook_speechname or t.nameoverride or (t.components.inspectable ~= nil and t.components.inspectable.nameoverride) or nil
        if speechname ~= nil and string.upper(speechname) ~= string.upper(entry) then
            AddInfo( "speechname", speechname )
        end

        if t.scrapbook_speechname ~= nil and string.lower(t.scrapbook_speechname) == string.lower(entry) then
            print(string.format("[!!!!]  inst.scrapbook_speechname = %s is unecessary in entry [ %s ]!", t.scrapbook_speechname, entry))
        end

        if t.scrapbook_speechname ~= nil and not STRINGS.CHARACTERS.GENERIC.DESCRIBE[string.upper(t.scrapbook_speechname)] then
            print(string.format("[!!!!]  Speech Name [ %s ] isn't defined in STRINGS.CHARACTERS.GENERIC.DESCRIBE!", t.scrapbook_speechname))
        end

		local speechstr = STRINGS.CHARACTERS.GENERIC.DESCRIBE[string.upper(speechname or entry)]

		local speechstatus = type(t.scrapbook_speechstatus) == "string" and string.upper(t.scrapbook_speechstatus) or t.scrapbook_speechstatus or "GENERIC"
		if speechstatus ~= "GENERIC" then
			AddInfo("speechstatus", t.scrapbook_speechstatus)
			if type(speechstatus) == "table" then
				local statusstr = ""
				for _, v in ipairs(speechstatus) do
					if type(v) == "string" then
						v = string.upper(v)
						statusstr = statusstr.."."..v
					else
						statusstr = statusstr.."["..v.."]"
					end
					speechstr = type(speechstr) == "table" and speechstr[v] or nil
				end
				if type(speechstr) ~= "string" then
					print(string.format("[!!!!]  Speech string STRINGS.CHARACTERS.GENERIC.DESCRIBE.%s%s isn't defined!", string.upper(t.scrapbook_speechname or entry), statusstr))
				end
			elseif type(speechstr) ~= "table" or speechstr[speechstatus] == nil then
				print(string.format("[!!!!]  Speech string STRINGS.CHARACTERS.GENERIC.DESCRIBE.%s.%s isn't defined!", string.upper(t.scrapbook_speechname or entry), speechstatus))
			end
		elseif type(speechstr) == "table" then
			if speechstr.GENERIC == nil and #speechstr == 0 then
				print(string.format("[!!!!]  Speech string STRINGS.CHARACTERS.GENERIC.DESCRIBE.%s.GENERIC isn't defined!", string.upper(t.scrapbook_speechname or entry)))
			end
		end

        if t.scrapbook_inspectonseen == nil and
            t.components.inspectable == nil and
            t.components.health == nil and
            t.prefab ~= "archive_switch_base"
        then
            print(string.format("[!!!!] [ %s ] cannot be inspected! Please add \"inst.scrapbook_inspectonseen = true\" to the prefab (common).", entry))
        end

        ---------------------------------::   SANITY   ::---------------------------------

        if t.scrapbook_sanityaura then
            AddInfo( "sanityaura", t.scrapbook_sanityaura )

        elseif t.components.sanityaura and Scrapbook_GetSanityAura(t) then
            AddInfo( "sanityaura", Scrapbook_GetSanityAura(t) )
        end

        ---------------------------------::   HEALTH   ::---------------------------------

        local maxhealth = not t.scrapbook_hidehealth and (t.scrapbook_maxhealth or (t.components.health ~= nil and t.components.health.maxhealth)) or nil
        if maxhealth ~= nil then
            if type(maxhealth) == "table" then
				maxhealth = string.format("%d-%d", math.min(unpack(maxhealth)), math.max(unpack(maxhealth)))
            end

            AddInfo( "health", maxhealth )
        end

        ---------------------------------::   DAMAGE   ::---------------------------------

        local damage = t.scrapbook_damage or (t.components.combat ~= nil and t.components.combat.defaultdamage) or nil
        if damage ~= nil then
            if type(damage) == "table" then
                local mod = not t.scrapbook_ignoreplayerdamagemod and t.components.combat ~= nil and t.components.combat.playerdamagepercent or 1
				local dmg1 = damage[1] * mod
				local dmg2 = damage[2] * mod
				damage = string.format("%d-%d", math.min(dmg1, dmg2), math.max(dmg1, dmg2))
            end

            if checkstring(damage) or damage > 0 then
                AddInfo( "damage", (checkstring(damage) or t.scrapbook_damage) and damage or damage * (t.components.combat.playerdamagepercent or 1) )
            end
        end

        local planardamage = t.scrapbook_planardamage or (t.components.planardamage ~= nil and t.components.planardamage.basedamage) or nil
        if planardamage ~= nil then
            if type(planardamage) == "table" then
				planardamage = string.format("%d-%d", math.min(unpack(planardamage)), math.max(unpack(planardamage)))
            end

            if checkstring(planardamage) or planardamage > 0 then
                AddInfo( "planardamage", planardamage )
            end
        end

        AddInfo( "areadamage", t.scrapbook_areadamage )

        ---------------------------------::   STACK   ::---------------------------------

        if t.components.stackable  then
            local stacksize = t.prefab == "wortox_soul" and TUNING.WORTOX_MAX_SOULS or t.components.stackable.maxsize

            AddInfo( "stacksize", stacksize )
        end

        ---------------------------------::   FOOD   ::---------------------------------

        if t.components.edible  then
            AddInfo( "hungervalue", t.scrapbook_hungervalue or t.components.edible.hungervalue )
            AddInfo( "healthvalue", t.scrapbook_healthvalue or t.components.edible.healthvalue )
            AddInfo( "sanityvalue", t.scrapbook_sanityvalue or t.components.edible.sanityvalue )
        end

        if t.components.edible and t.components.edible.foodtype  then
            AddInfo( "foodtype",   t.components.edible.foodtype )

            if not STRINGS.SCRAPBOOK.FOODTYPE[t.components.edible.foodtype] then
                print(string.format("[!!!!]  Food Type [ %s ] isn't defined in STRINGS.SCRAPBOOK.FOODTYPE!", t.components.edible.foodtype))
            end
        end

        ---------------------------------::   WEAPON   ::---------------------------------

        if (t.components.weapon or t.scrapbook_weapondamage) and not t.scrapbook_nodamage then
            if t.prefab == "bomb_lunarplant" then
                AddInfo( "weapondamage", t.components.weapon.damage )
                AddInfo( "planardamage", TUNING.BOMB_LUNARPLANT_PLANAR_DAMAGE )
                AddInfo( "weaponrange",  t.components.weapon.hitrange )
            else
                if t.scrapbook_weapondamage or (t.components.weapon and t.components.weapon.damage) then

                    local weapondamage = t.scrapbook_weapondamage

                    if type(weapondamage) == "table" then
						weapondamage = string.format("%d-%d", math.min(unpack(weapondamage)), math.max(unpack(weapondamage)))
                    end

                    if not weapondamage and type(t.components.weapon.damage) == "function" then
                        print(string.format(">> Prefab [ %s ] has a function defined for components.weapon.damage!", t.prefab))

                    else
                        if not weapondamage and t.components.weapon.damage then
                            weapondamage = t.components.weapon.damage
                        end
                        AddInfo( "weapondamage", weapondamage )
                    end
                end

                local hitrange = t.scrapbook_weaponrange or (t.components.weapon ~= nil and t.components.weapon.hitrange) or nil
                if hitrange ~= nil then
                    AddInfo( "weaponrange", hitrange )
                end
            end
        end

        ---------------------------------::   ARMOR   ::---------------------------------

        if t.components.armor then
            AddInfo( "armor", t.components.armor.maxcondition )
            AddInfo( "absorb_percent", t.components.armor.absorb_percent )

            if t.components.planardefense and t.components.planardefense.basedefense > 0 then
                AddInfo( "armor_planardefense", t.components.planardefense.basedefense )
            end
        end

        ---------------------------------::   TOOL   ::---------------------------------

        if t.components.finiteuses  then
            -- FIXME(JBK): This is a bad assumption for tools that have multiple uses with different use rates but will fix up most cases.
            local count = 0
            for action in pairs(t.components.finiteuses.consumption) do
                if action ~= ACTIONS.REMOVELUNARBUILDUP and action ~= ACTIONS.TERRAFORM_REMOVE then
                    count = count + 1
                end
            end

            local rate = 1
            if count == 1 then -- Only apply the modifier for if there is one consumer type.
                local k, v
                while true do
                    k, v = next(t.components.finiteuses.consumption)
                    if k ~= ACTIONS.REMOVELUNARBUILDUP and k ~= ACTIONS.TERRAFORM_REMOVE then
                        rate = v
                        break
                    end
                end
            end

            for _, cmpname in ipairs(scrapbook_finiteuses_useamount_modifiers) do
                if t.components[cmpname] ~= nil then
                    rate = t.components[cmpname].use_amount or rate
                    break
                end
            end

            AddInfo( "finiteuses", (t.components.finiteuses.total / rate) )
        end

        local _forgerepairmaterial = t.components.forgerepairable ~= nil and t.components.forgerepairable.repairmaterial or nil

        if _forgerepairmaterial ~= nil and REPAIR_MATERIAL_DATA[_forgerepairmaterial] ~= nil then
            AddInfo( "forgerepairable", REPAIR_MATERIAL_DATA[_forgerepairmaterial] )
        end

        local _repairmaterial = t.components.repairable ~= nil and t.components.repairable.repairmaterial or nil
        if _repairmaterial and REPAIR_MATERIAL_DATA[_repairmaterial] ~= nil then
            if not t.components.repairable.checkmaterialfn then
                AddInfo( "repairitems", REPAIR_MATERIAL_DATA[_repairmaterial] )

            else
                local valid_materials = {}

                for i, mat in ipairs(REPAIR_MATERIAL_DATA[_repairmaterial]) do
                    local mat_inst = SpawnPrefab(mat)

                    if mat_inst ~= nil and t.components.repairable.checkmaterialfn(t, mat_inst) then
                        table.insert(valid_materials, mat)
                    end

                    if mat_inst ~= nil then
                        mat_inst:Remove()
                    end
                end

                AddInfo( "repairitems", valid_materials )
            end
        end

        if t.components.tool ~= nil then
            local actions = {}
            for action, _ in pairs(t.components.tool.actions) do
                table.insert(actions, action.id)
            end
            table.sort(actions)
            AddInfo( "toolactions", actions )
        end

        ---------------------------------::   BUILD   ::---------------------------------

        AddInfo( "scale", t.scrapbook_scale )
        AddInfo( "animpercent", t.scrapbook_animpercent ~= nil and math.clamp(t.scrapbook_animpercent, 0, 1) or nil)
        AddInfo( "overridebuild", t.scrapbook_overridebuild )
        AddInfo( "hide", t.scrapbook_hide )
        AddInfo( "hidesymbol", t.scrapbook_hidesymbol )

        -- AnimState:GetCurrentBankName is an unreliable function that should only
        -- be used in dev environments. DO NOT use it in the game code.
        AddInfo( "build", t.scrapbook_build or t.AnimState:GetBuild() )
        AddInfo( "bank",  t.scrapbook_bank or t.AnimState:GetCurrentBankName() ) --see comments above
        AddInfo( "anim",  anim )

        AddInfo( "facing", t.scrapbook_facing )

        AddInfo( "multcolour", t.scrapbook_multcolour )
        AddInfo( "alpha", t.scrapbook_alpha )

        if t.scrapbook_overridedata then
            if type(t.scrapbook_overridedata[1]) ~= "table" then
                AddInfo( "overridesymbol", t.scrapbook_overridedata )
            else
                local overrides = {}

                for _, tbl in ipairs(t.scrapbook_overridedata) do
                    table.insert(overrides, string.format('{"%s"}', table.concat(tbl, '", "')))
                end

                AddInfo( "overridesymbol", string.format("{%s}", table.concat(overrides, ", ")))
            end

        elseif t:HasTag("campfire") and entry ~= "cotl_tabernacle_level3" then
            local blueflame = t:HasTag("blueflame")

            local override = {
                "flames_wide",                                      -- Campfire Symbol.
                blueflame and "coldfire_fire"   or "campfire_fire", -- Fire Build.
                blueflame and "coldflames_wide" or "flames_wide",   -- Fire Symbol.
            }

            AddInfo( "overridesymbol", override)
        end

        if t.scrapbook_symbolcolours then
            if type(t.scrapbook_symbolcolours[1]) ~= "table" then
                AddInfo( "symbolcolours", t.scrapbook_symbolcolours )
            else
                local overrides = {}

                for _, tbl in ipairs(t.scrapbook_symbolcolours) do
                    table.insert(overrides, string.format('{"%s"}', table.concat(tbl, '", "')))
                end

                AddInfo( "symbolcolours", string.format("{%s}", table.concat(overrides, ", ")))
            end
        end

        if t.scrapbook_usepointfiltering then
            AddInfo( "usepointfiltering", true)
        end

        -- TODO(DiogoW): Refactor this.

        if t.prefab == "robin" then
            AddInfo( "animoffsety",  -8 )
        end
        if t.prefab == "robin_winter" then
            AddInfo( "animoffsety",  -15 )
            AddInfo( "animoffsetbgy",  15 )
        end
        if t.prefab == "friendlyfruitfly" then
            AddInfo( "animoffsety",  65 )
        end
        if t.prefab == "fruitfly" then
            AddInfo( "animoffsety",  65 )
        end
        -------------------
        if t.prefab == "minotaur" then
            AddInfo( "animoffsetx",  5 )
        end
        if t.prefab == "lordfruitfly" then
            AddInfo( "animoffsety",  70 )
        end
        if t.prefab == "moonbutterfly" then
            AddInfo( "animoffsetx",  15 )
        end
        if t.prefab == "bee" then
            AddInfo( "animoffsety",  150 )
        end
        if t.prefab == "killerbee" then
            AddInfo( "animoffsety",  150 )
        end
        if t.prefab == "lightflier" then
            AddInfo( "animoffsety",  70 )
        end
        if t.prefab == "beeguard" then
            AddInfo( "animoffsety",  100 )
        end
        if t.prefab == "mosquito" then
            AddInfo( "animoffsety",  100 )
            AddInfo( "animoffsetx",  -20 )
        end
        if t.prefab == "moon_altar_seed" then
            AddInfo( "animoffsety",  20 )
            AddInfo( "animoffsetx",  25 )
        end
        if t.prefab == "moon_altar_glass" then
            AddInfo( "animoffsety",  20 )
            AddInfo( "animoffsetx",  25 )
        end
        if t.prefab == "moon_altar_icon" then
            AddInfo( "animoffsety",  25 )
            AddInfo( "animoffsetx",  25 )
        end
        if t.prefab == "moon_altar_ward" then
            AddInfo( "animoffsety",  20 )
            AddInfo( "animoffsetx",  25 )
        end
        if t.prefab == "moon_altar_crown" then
            AddInfo( "animoffsety",  -20 )
            AddInfo( "animoffsetx",  25 )
            AddInfo( "animoffsetbgy",  30 )
        end
        if t.prefab == "shroomcake" then
            AddInfo( "animoffsety",  -20 )
            AddInfo( "animoffsetbgy",  25 )
        end
        if t.prefab == "vegstinger" then
            AddInfo( "animoffsety",  -10 )
        end
        if t.prefab == "watermelon_oversized" then
            AddInfo( "animoffsety",  -20 )
            AddInfo( "animoffsetbgy",  30 )
        end
        if t.prefab == "saddle_war" then
            AddInfo( "animoffsety",  -20 )
            AddInfo( "animoffsetbgy",  30 )
        end
        if t.prefab == "bunnyman" then
            AddInfo( "animoffsetx",  20 )
        end
        if t.prefab == "bernie_active" then
            AddInfo( "animoffsety",  60 )
            AddInfo( "animoffsetbgy",  -50 )
        end
        if t.prefab == "lightcrab" then
            AddInfo( "animoffsety",  60 )
            AddInfo( "animoffsetbgy",  -50 )
        end
        if t.prefab == "fused_shadeling_bomb" then
            AddInfo( "animoffsety",  60 )
            AddInfo( "animoffsetbgy",  -50 )
        end
        if t.prefab == "smallghost" then
            AddInfo( "animoffsety",  60 )
        end
        if t.prefab == "eyeofterror_mini" then
            AddInfo( "animoffsety",  40 )
        end
        if t.prefab == "bananajuice" then
            AddInfo( "animoffsety",  -20 )
        end

        AddInfo( "animoffsetx",  t.scrapbook_animoffsetx )
        AddInfo( "animoffsety",  t.scrapbook_animoffsety )

        AddInfo( "animoffsetbgx",  t.scrapbook_animoffsetbgx )
        AddInfo( "animoffsetbgy",  t.scrapbook_animoffsetbgy )

        if t.scrapbook_bb_x_extra or t.scrapbook_bb_y_extra then
            AddInfo( "bb_x_extra",  t.scrapbook_bb_x_extra or 0 )
            AddInfo( "bb_y_extra",  t.scrapbook_bb_y_extra or 0 )
        end

        ---------------------------------::   WATERPROOFER   ::---------------------------------

        if t.components.waterproofer and t.components.waterproofer:GetEffectiveness() > 0 then
            AddInfo( "waterproofer",  t.components.waterproofer:GetEffectiveness() )
        end

        ---------------------------------::   INSULATOR   ::---------------------------------

        if t.components.insulator then
            AddInfo( "insulator", t.components.insulator:GetInsulation() )
            AddInfo( "insulator_type", t.components.insulator.type )
        end

        ---------------------------------::   DAPPERNESS   ::---------------------------------

        if t.components.equippable and t.components.equippable.dapperness ~= 0 then
            AddInfo( "dapperness",  t.components.equippable.dapperness )
        end

        ---------------------------------::   FUELED   ::---------------------------------

        if t.components.fueled then
            AddInfo( "fueledmax",    t.scrapbook_fueled_max or t.components.fueled.maxfuel  )
            AddInfo( "fueledrate",   t.scrapbook_fueled_rate or t.components.fueled.rate    )
            AddInfo( "fueledtype1",  t.components.fueled.fueltype )
            AddInfo( "fueleduses",   t.scrapbook_fueled_uses )

            if t.components.fueled.secondaryfueltype then
                AddInfo( "fueledtype2",  t.components.fueled.secondaryfueltype )
            end
        end

        local fueled = t.components.fueled
        if fueled ~= nil and (fueled.fueltype == FUELTYPE.USAGE or fueled.secondaryfueltype == FUELTYPE.USAGE) and not fueled.no_sewing then
            AddInfo( "sewable", true )
        end

        ---------------------------------::   FUEL   ::---------------------------------

        if t.components.fuel and t.components.inventoryitem then
            AddInfo( "fueltype",  t.components.fuel.fueltype )
            AddInfo( "fuelvalue",  t.components.fuel.fuelvalue )
        end

        if t:HasTag("lightbattery") then
            AddInfo( "lightbattery", true )
        end

        ---------------------------------::   PERISHABLE   ::---------------------------------

        if t.scrapbook_persishable then
            AddInfo( "perishable",  t.scrapbook_persishable )
        elseif t.components.perishable then
            AddInfo( "perishable",  t.components.perishable.perishtime )
        end

        ---------------------------------::   OAR   ::---------------------------------

        if t.components.oar then
            AddInfo( "oar_force",  t.components.oar.force )
            AddInfo( "oar_velocity",  t.components.oar.max_velocity )
        end

        ---------------------------------::   TACKLE   ::---------------------------------

        if t.components.oceanfishingtackle ~= nil then
            if t.components.oceanfishingtackle.casting_data then
                AddInfo( "float_range", t.components.oceanfishingtackle.casting_data.dist_max + 5)
                AddInfo( "float_accuracy", t.components.oceanfishingtackle.casting_data.dist_min_accuracy)
            end
            if t.components.oceanfishingtackle.lure_data then
                AddInfo( "lure_charm", t.components.oceanfishingtackle.lure_data.charm)
                AddInfo( "lure_dist", t.components.oceanfishingtackle.lure_data.dist_max)
                AddInfo( "lure_radius", t.components.oceanfishingtackle.lure_data.radius)
            end
        end

        ---------------------------------::   WORKABLE   ::---------------------------------

        if t.scrapbook_workable then
            AddInfo( "workable",  t.scrapbook_workable.id )
        elseif t.components.workable and t.components.workable.action and t.components.workable.workleft > 0 then
            AddInfo( "workable",  t.components.workable.action.id )
        end

        ---------------------------------::   PICKABLE   ::---------------------------------

        if t.components.pickable then
            AddInfo( "pickable", true )
        end

        ---------------------------------::   HARVESTABLE   ::---------------------------------

        if t.components.harvestable then
            AddInfo( "harvestable", true )
        end

        ---------------------------------::   STEWER   ::---------------------------------

        if t.components.stewer then
            AddInfo( "stewer", true )
        end

        ---------------------------------::   ACTIVATABLE   ::---------------------------------

        if t.components.activatable ~= nil and t.GetActivateVerb ~= nil then
            AddInfo( "activatable", t:GetActivateVerb(ThePlayer) )
        end

        ---------------------------------::   FISHABLE   ::---------------------------------

        if t.components.fishable then
            AddInfo( "fishable", true )
        end

        ---------------------------------::   BURNABLE   ::---------------------------------

        if t.components.burnable ~= nil and
            not t.components.burnable.ignorefuel and
            t.components.burnable.canlight and
            not table.contains({"creature", "giant"}, thingtype)
        then
            AddInfo( "burnable", true )
        end

        ---------------------------------::   SNOWMAN DECO   ::---------------------------------

        if t.components.snowmandecor ~= nil then                    
            AddInfo( "snowmandecor", true )
        end

        -----------------------------::   OBSTACLE FLOATER   ::------------------------------

        local _floater = t.components.floater
        if _floater ~= nil and _floater.bob_percent == 0 and not t.projectiledelay--[[to exclude king_cane]] then
            AddInfo( "floater", {_floater.size, _floater.vert_offset or 0, _floater.xscale, _floater.yscale} )
        end

        ---------------------------------::   SADDLE   ::---------------------------------

        local _saddler = t.components.saddler
        if _saddler ~= nil then
            if _saddler.bonusdamage > 0 or t.components.planardamage then
                AddInfo( "weapondamage", _saddler.bonusdamage )
            end

            AddInfo( "absorb_percent", _saddler.absorbpercent )

            if t.components.planardefense and t.components.planardefense.basedefense > 0 then
                AddInfo( "armor_planardefense", t.components.planardefense.basedefense )
            end
        end

        -----------------------------::   SLINGSHOT AMMO   ::--------------------------------

        if t.ammo_def ~= nil then
            if t.ammo_def.damage ~= nil and t.ammo_def.damage > 0 then
                AddInfo( "weapondamage", t.ammo_def.damage )
            end

            if t.ammo_def.planar ~= nil and t.ammo_def.planar > 0 then
                AddInfo( "planardamage", t.ammo_def.planar )
            end
        end

        ---------------------------------::   DEPENDENCIES   ::---------------------------------

        local _deps = t.scrapbook_deps or shallowcopy(Prefabs[entry].deps)

        local deps = {}

        for i, dep in ipairs(_deps) do
            deps[dep] = true
        end

        if t.components.prototyper and t.prefab ~= "bookstation" then

            for recipe, recipedata in pairs(AllRecipes) do
                local found = false
                for tech,level in pairs(recipedata.level) do
                    if level > 0 then
                        for tree, num in pairs(t.components.prototyper.trees) do
                            if tech == tree and (num >= level or (t.prefab == "carpentry_station" and num > 0)) then
                                deps[tostring(recipe)] = true
                                found = true
                                break
                            end
                        end
                        if found then
                            break
                        end
                    end
                end
            end
        end

        local statue_sketch = AllRecipes[entry.."_sketch"]
        if statue_sketch ~= nil and NOT_ALLOWED_RECIPE_TECH[statue_sketch.level] then
            print(string.format("[!!!!] [ %s ] sketch is only available during a specific Chinese new year... So the statue don't go into the scrapbook.", entry))
        end

        local recipe = AllRecipes[t.prefab]

        if recipe ~= nil then
            if NOT_ALLOWED_RECIPE_TECH[recipe.level] then
                print(string.format("[!!!!] [ %s ] is from a Chinese New Year event... These don't go into the scrapbook.", entry))
            end

            if recipe.builder_tag or recipe.builder_skill then
                ------  CRAFTING ICON  ------
                local character = RECIPE_BUILDER_TAG_LOOKUP[recipe.builder_tag] or Scrapbook_GetSkillOwner(recipe.builder_skill)

                if character ~= nil then
                    AddInfo( "craftingprefab", character )
                else
                    print(string.format("[!!!!]  Recipe builder tag/skill [ %s ] isn't in RECIPE_BUILDER_TAG_LOOKUP or isn't a skilltree skill...", recipe.builder_tag))
                end
            end

            for _, data in ipairs(recipe.ingredients) do
                deps[data.type] = true
            end
        end

        -- Loot.
        if t.components.lootdropper ~= nil then
            for dep, _ in pairs(t.components.lootdropper:GetAllPossibleLoot(true)) do
                deps[dep] = true
            end
        end

        if t.components.erasablepaper ~= nil then
            deps[t.components.erasablepaper.erased_prefab] = true
        end

        -- Deployable / Kits.
        local item_prefab = entry.."_item"
        if scrapbookprefabs[item_prefab] then
            deps[item_prefab] = true
        end

        local kit_prefab = entry.."_kit"
        if scrapbookprefabs[kit_prefab] then
            deps[kit_prefab] = true
        end

        local _perishable = t.components.perishable
        if _perishable ~= nil and _perishable.onperishreplacement ~= nil then
            deps[_perishable.onperishreplacement] = true
        end

        -- Spawners.
        local _childspawner = t.components.childspawner
        if _childspawner ~= nil then
            if _childspawner.childname ~= "" then
                deps[_childspawner.childname] = true

            end
            if _childspawner.rarechild ~= nil then
                deps[_childspawner.rarechild] = true
            end
        end

        local _spawner = t.components.spawner
        if _spawner ~= nil and _spawner.childname ~= nil then
            deps[_spawner.childname] = true
        end

        local _periodicspawner = t.components.periodicspawner
        if _periodicspawner ~= nil and _periodicspawner.prefab ~= nil then
            deps[_periodicspawner.prefab] = true
        end

        local product_components = { "pickable", "cookable", "dryable", "harvestable" }

        for i, cmpname in ipairs(product_components) do
            local _cmp = t.components[cmpname]
            if _cmp ~= nil then
                if _cmp.product ~= nil then
                    deps[_cmp.product] = true
                end
            end
        end

        if t.components.waxable ~= nil and not t.components.waxable:NeedsSpray() then
            deps.beeswax = true
        end

        -- Forge Repair Kits.
        if _forgerepairmaterial ~= nil and REPAIR_MATERIAL_DATA[_forgerepairmaterial] ~= nil then
            for i, mat in ipairs(REPAIR_MATERIAL_DATA[_forgerepairmaterial]) do
                deps[mat] = true
            end
        end

        -- Upgradeable: Upgrade types.
        local _upgradetype = t.components.upgradeable ~= nil and t.components.upgradeable.upgradetype or nil
        if _upgradetype ~= nil and REPAIR_MATERIAL_DATA[_upgradetype] ~= nil then
            for i, mat in ipairs(REPAIR_MATERIAL_DATA[_upgradetype]) do
                deps[mat] = true
            end
        end

        if t.scrapbook_adddeps then
            for i, dep in ipairs(t.scrapbook_adddeps) do
                if not table.contains(deps, dep) then
                    deps[dep] = true
                else
                    print(string.format("[!!!!]  Dependency [ %s ] is duplicated in entry [ %s ]...", dep, entry))
                end
            end
        end

        if t.scrapbook_removedeps then
            for i, dep in ipairs(t.scrapbook_removedeps) do
                deps[dep] = nil
            end
        end

        -- Remove itself if it exists.
        deps[entry] = nil

        for dep, _ in pairs(shallowcopy(deps)) do
            if checkstring(dep) and dep:find("_blueprint") then
                deps.blueprint = true
            end

            if checkstring(dep) and dep:find("_sketch") then
                deps.sketch = true
            end

            if not scrapbookprefabs[dep] then
                deps[dep] = nil
            end
        end

        if next(deps) ~= nil then
            deps = table.getkeys(deps)
            table.sort(deps)
            AddInfo( "deps", deps )
        end

        ---------------------------------::   NOTES   ::---------------------------------

        local notes = {} -- Array of strings.

        if t:HasTag("shadow_aligned") then
            table.insert(notes, "shadow_aligned=true")
        end

        if t:HasTag("lunar_aligned") then
            table.insert(notes, "lunar_aligned=true")
        end

        if next(notes) ~= nil then
            AddInfo( "notes", string.format("{%s}", table.concat(notes, ", ")) )
        end

        ---------------------------------::   SPECIAL INFO   ::---------------------------------

        if t.scrapbook_specialinfo ~= nil then
            local info = string.upper(t.scrapbook_specialinfo)

            if info ~= string.upper(t.scrapbook_prefab or entry) then
                AddInfo( "specialinfo", info)
                specialinfo_list[info] = true

                if not STRINGS.SCRAPBOOK.SPECIALINFO[info] then
                    print(string.format("[!!!!]  Special Information [ %s ] for entry [ %s ] isn't defined in STRINGS.SCRAPBOOK.SPECIALINFO!", info, entry))
                end
            elseif not SKIP_SPECIALINFO_CHECK[info] then
                print(string.format("[!!!!]  Special Information [ %s ] for entry [ %s ] isn't required, as it's the name of the prefab!", info, entry))
            end
        else
            specialinfo_list[string.upper(t.scrapbook_prefab or entry)] = true
        end

        ---------------------------------::   END   ::---------------------------------

        t:Remove()
    end

    for info, _ in pairs(STRINGS.SCRAPBOOK.SPECIALINFO) do
        if specialinfo_list[info] == nil then
            print(string.format("[!!!!]  Special Information [ %s ] is in STRINGS.SCRAPBOOK.SPECIALINFO, but it's unused!", info))
        end
    end

    if print_missing_icons then
        print("\n\nScrapbook Missing Icons:\n")
        local str = {}
        for i, data in ipairs(icons_missing) do
            table.insert(
                str,
                string.format(
                    "%s:\n    File: %s.fla\n    Anim: %s%s",
                    data.icon or "??",
                    data.file or "??",
                    data.anim or "??",
                    data.hide ~= nil and string.format("\n    Hide Layers: [ %s ]", data.hide) or ""
                )
            )
        end

        print("\n"..table.concat(str, "\n\n"))
    end

    Scrapbook_WriteToFile(scrapbookdata)

    WORLD_SPECIAL_EVENT = _specialevent

    exporter_data_helper:write("}\n")
    exporter_data_helper:close()

	CREATING_SCRAPBOOK_DATA = nil

    d_unlockscrapbook()

    ThePlayer.HUD:OpenScrapbookScreen()
    ThePlayer.HUD.scrapbookscreen:DEBUG_REIMPORT_DATASET()
    ThePlayer.HUD:OpenScrapbookScreen() -- Reopen to rebuild screen.

    print(prettyline)
end

function d_unlockscrapbook()
    TheScrapbookPartitions:DebugUnlockEverything()
end

function d_erasescrapbookentrydata(entry)
    if scrapbookprefabs[entry] == nil then
        print("!!!! Invalid scrapbook entry !!!!")

        return
    end

    TheScrapbookPartitions:UpdateStorageData(hash(entry), -1)
end

local WAXED_PLANTS = require "prefabs/waxed_plant_common"

function d_waxplant(plant)
    plant = plant or ConsoleWorldEntityUnderMouse()

    local wax = c_spawn("beeswax_spray")

    WAXED_PLANTS.WaxPlant(plant, nil, wax)

    wax:Remove()
end

local IGNORE_PATTERN_checkmissingscrapbookentries =
{
    "_FMT",
    "QUAGMIRE",
    "LAVAARENA",
    "SRAPBOOOK",
    "CARNIVAL",
    "_SKETCH",
    "_BUILDER",
    "YOTC",
    "YOTB",
    "_BLUEPRINT",
}

function d_checkmissingscrapbookentries()
    for key, string in pairs(STRINGS.NAMES) do
        local ok = true
        for i, pattern in ipairs(IGNORE_PATTERN_checkmissingscrapbookentries) do
            ok = key:find(pattern) == nil

            if not ok then
                break
            end
        end

        if ok and not scrapbookprefabs[string.lower(key)] then
            print(string.lower(key))
        end
    end
end

--------------------------------------------------------------------------------------------------------------------

-- Hash distribution checks for collisions.
local function _testhash(word, results)
    local collision = nil
    local hashed = hash(word)
    if results[hashed] then
        print("COLLISION", word, hashed)
        collision = true
    end
    results[hashed] = true
    return collision
end
local function _getbins(bitswanted, results)
    local mask = 2 ^ bitswanted - 1
    local bins = {}
    for i = 0, mask do
        bins[i + 1] = 0
    end
    for hashed, _ in pairs(results) do
        local v = bit.band(mask, hashed) + 1
        bins[v] = bins[v] + 1
    end
    return bins
end
local function _printbins(bins, total, collisions)
    local binsmax = #bins
    local highestdiff = -1
    for i = 1, binsmax do
        local v = bins[i]
        local diff = math.abs(100 - ((v * binsmax * 100) / total))
        if diff > highestdiff then
            highestdiff = diff
        end
        print(string.format("Bitmask %02X has %d words diff %.1f%%", i - 1, v, diff))
    end
    print(string.format("Avg: %.1f, Highest Diff: %.1f%%, Collisions: %d", total / binsmax, highestdiff, collisions))
end

function d_testhashes_random(bitswanted, tests)
    bitswanted = math.min(bitswanted or 4, 8)
    tests = tests or 10000

    local printables = {}
    for i = 0x20, 0x7E do -- ASCII
        printables[i - 0x20 + 1] = string.char(i)
    end
    local printableslen = #printables

    local results = {}
    local collisions = 0
    for test = 1, tests do
        local worddata = {}
        local len = math.random(6, 18)
        for l = 1, len do
            worddata[l] = printables[math.random(1, printableslen)]
        end
        local word = table.concat(worddata, "")
        if _testhash(word, results) then
            collisions = collisions + 1
        end
    end

    local bins = _getbins(bitswanted, results)
    _printbins(bins, tests, collisions)
end

function d_testhashes_prefabs(bitswanted)
    bitswanted = math.min(bitswanted or 4, 8)

    local results = {}
    local total = 0
    local collisions = 0
    for word, _ in pairs(Prefabs) do
        if _testhash(word, results) then
            collisions = collisions + 1
        end
        total = total + 1
    end

    local bins = _getbins(bitswanted, results)
    _printbins(bins, total, collisions)
end

function d_testworldstatetags()
    print("Testing 6 set.")
    WORLDSTATETAGS.DecodeTags("WS:/")
    WORLDSTATETAGS.DebugPrintTags()

    print("Testing 2 set.")
    WORLDSTATETAGS.DecodeTags("WS:D")
    WORLDSTATETAGS.DebugPrintTags()

    print("Testing all set.")
    WORLDSTATETAGS.DecodeTags("WS://////////////////")
    WORLDSTATETAGS.DebugPrintTags()

    WORLDSTATETAGS.ClearAllTags()
    WORLDSTATETAGS.SetTagEnabled("SHADOW_RIFTS_ACTIVE", true)

    print("Testing 6 blank with merge.")
    WORLDSTATETAGS.DecodeTags("WS:A", true)
    WORLDSTATETAGS.DebugPrintTags()

    print("Testing all blank with merge.")
    WORLDSTATETAGS.DecodeTags("WS:AAAAAAAAAAAAAAAAAA", true)
    WORLDSTATETAGS.DebugPrintTags()

    print("Testing 1 set with merge.")
    WORLDSTATETAGS.DecodeTags("WS:B", true)
    WORLDSTATETAGS.DebugPrintTags()

    print("Testing all set with merge.")
    WORLDSTATETAGS.DecodeTags("WS://////////////////", true)
    WORLDSTATETAGS.DebugPrintTags()
end

local function worldtopology_createent(worldtopologyvisuals, x, z, icon, labelstr)
    local inst = CreateEntity()
    table.insert(worldtopologyvisuals, inst)
    --[[Non-networked entity]]
    inst.entity:SetCanSleep(false)
    inst.persists = false

    inst.entity:AddTransform()
    inst.entity:AddAnimState()
    inst.entity:AddMiniMapEntity()

    inst:AddTag("CLASSIFIED")
    inst:AddTag("NOCLICK")

    inst.MiniMapEntity:SetCanUseCache(false)
    inst.MiniMapEntity:SetIsProxy(true)
    inst.MiniMapEntity:SetDrawOverFogOfWar(true)
    inst.MiniMapEntity:SetIcon(icon)

    inst.AnimState:SetBank("razor")
    inst.AnimState:SetBuild("swap_razor")
    inst.AnimState:PlayAnimation("idle")
    inst.AnimState:SetLightOverride(1)
    inst.AnimState:SetAddColour(.2, .5, .2, 0)

    inst.Transform:SetPosition(x, 0, z)

    if labelstr then
        local label = inst.entity:AddLabel()
        label:SetFontSize(32)
        label:SetFont(BODYTEXTFONT)
        label:SetWorldOffset(0, 0, 0)
        label:SetText(labelstr)
        label:SetColour(1, 1, 1)
        label:Enable(true)
    end

    return inst
end
function d_gotoworldtopologyindex(nodexindex)
    if not TheWorld or not ThePlayer then
        return
    end
    local node = TheWorld.topology.nodes[nodexindex]
    ThePlayer.Transform:SetPosition(node.cent[1], 0, node.cent[2])
end
function d_drawworldtopology()
    if not TheWorld then
        return
    end
    local worldtopologyvisuals = TheWorld.debug_worldtopologyvisuals
    if worldtopologyvisuals then
        for _, v in ipairs(worldtopologyvisuals) do
            if v:IsValid() then
                v:Remove()
            end
        end
        worldtopologyvisuals = nil
    else
        worldtopologyvisuals = {}
        local nodes = TheWorld.topology.nodes
        for i, node in ipairs(nodes) do
            local node_x = node.cent[1]
            local node_z = node.cent[2]
            worldtopology_createent(worldtopologyvisuals, node.x, node.y, "greenmooneye.png", nil)
            worldtopology_createent(worldtopologyvisuals, node_x, node_z, "bluemooneye.png", tostring(i))
            for i = 1, #node.poly do
                local v1 = node.poly[(i == 1 and #node.poly) or (i - 1)]
                local v2 = node.poly[i]
                local distmod = math.ceil(math.sqrt(distsq(v1[1], v1[2], v2[1], v2[2])) / 8)
                for j = 0, distmod - 1 do
                    local x = Lerp(v1[1], v2[1], j / distmod)
                    local z = Lerp(v1[2], v2[2], j / distmod)
                    worldtopology_createent(worldtopologyvisuals, x, z, (j == 0 and "yellowmooneye.png") or "redmooneye.png", nil)
                end
            end
            for _, neighbourid in ipairs(node.neighbours) do
                local neighbour = nodes[neighbourid]
                local neighbour_x = neighbour.cent[1]
                local neighbour_z = neighbour.cent[2]
                local dx, dz = neighbour_x - node_x, neighbour_z - node_z
                local dist = math.sqrt(dx * dx + dz * dz)
                if dist > 0 then
                    dx, dz = dx / dist, dz / dist
                else
                    local theta = PI2 * math.random()
                    dx, dz = math.cos(theta), math.sin(theta)
                end
                worldtopology_createent(worldtopologyvisuals, node_x + dx * 8, node_z + dz * 8, "orangemooneye.png", tostring(neighbourid))
            end
        end
    end
    TheWorld.debug_worldtopologyvisuals = worldtopologyvisuals
end
local wandertopology
function d_drawworldroute(routename)
    if not TheWorld then
        return
    end

    local wandertopologyvisuals = TheWorld.debug_wandertopologyvisuals
    if wandertopologyvisuals then
        for _, v in ipairs(wandertopologyvisuals) do
            if v:IsValid() then
                v:Remove()
            end
        end
        wandertopologyvisuals = nil
    else
        local worldroutes = TheWorld.components.worldroutes
        if not worldroutes then
            return
        end

        local route = worldroutes:GetRoute(routename)
        if not route then
            return
        end

        wandertopologyvisuals = {}
        for i = 1, #route do
            local pt1 = route[(i == 1 and #route) or (i - 1)]
            local pt2 = route[i]
            local distmod = math.ceil(math.sqrt(distsq(pt1.x, pt1.z, pt2.x, pt2.z)) / 2)
            for j = 0, distmod - 1 do
                local x = Lerp(pt1.x, pt2.x, j / distmod)
                local z = Lerp(pt1.z, pt2.z, j / distmod)
                worldtopology_createent(wandertopologyvisuals, x, z, "purplemooneye.png")
            end
        end
    end
    TheWorld.debug_wandertopologyvisuals = wandertopologyvisuals
end

local function GetAvgCenterOfTask(task_name, manager)
    local num = 0
    local x, y = 0, 0
    --
    for i, id in ipairs(TheWorld.topology.ids) do
        local node = TheWorld.topology.nodes[i]
        if id:find(task_name) and (manager == nil or manager:Debug_IsNodeValidForMigration(id)) then
            num = num + 1
            x, y = x + node.cent[1], y + node.cent[2]
        end
    end
    --
    return num ~= 0 and Vector3(x / num, 0, y / num) or Vector3(0, 0, 0)
end
function d_drawworldbirdmigration()
    if not TheWorld then
        return
    end
    local worldmigrationvisuals = TheWorld.debug_worldmigrationvisuals
    if worldmigrationvisuals then
        for _, v in ipairs(worldmigrationvisuals) do
            if v:IsValid() then
                v:Remove()
            end
        end
        worldmigrationvisuals = nil
    else
        worldmigrationvisuals = {}

        local manager = TheWorld.components.migrationmanager
        local migrationmap = manager and manager:Debug_GetMigrationMap()
        if not migrationmap then
            return
        end

        local migrationpopulations = manager:Debug_GetMigrationPopulations()

        for task, data in pairs(migrationmap) do
            local pos = GetAvgCenterOfTask(task, manager)
            worldtopology_createent(worldmigrationvisuals, pos.x, pos.z, "oceanwhirlbigportal.png", task)

            local i = 0
            -- for bird_type, populations in pairs(migrationpopulations) do
            --     i = i + 1
            --     for task_name, data in pairs(populations) do
            --         if task_name == task then
            --             local str = data.current.." "..bird_type
            --             worldtopology_createent(worldmigrationvisuals, pos.x + i * 5, pos.z + i * 5, "greenmooneye.png", str)
            --             break
            --         end
            --     end
            -- end

            for neighbor in pairs(data.neighbours) do
                local neighborpos = GetAvgCenterOfTask(neighbor, manager)

                local distmod = math.ceil(math.sqrt(distsq(pos.x, pos.z, neighborpos.x, neighborpos.z)) / 8)
                for j = 0, distmod - 1 do
                    local x = Lerp(pos.x, neighborpos.x, j / distmod)
                    local z = Lerp(pos.z, neighborpos.z, j / distmod)
                    worldtopology_createent(worldmigrationvisuals, x, z, "purplemooneye.png", nil)
                end
            end
        end
    end
    TheWorld.debug_worldmigrationvisuals = worldmigrationvisuals
end

function d_printworldroutetime(routename, speed, bonus)
    if not TheWorld then
        return
    end
    local worldroutes = TheWorld.components.worldroutes
    if not worldroutes then
        return
    end
    local route = worldroutes:GetRoute(routename)
    if not route then
        return
    end
    local dist = 0
    local pt = route[1]
    local pt2
    for i = 2, #route do
        pt2 = route[i]
        dist = dist + (pt - pt2):Length()
        pt = pt2
    end
    pt2 = route[1]
    dist = dist + (pt - pt2):Length()
    print(dist, dist / speed, dist / (speed * bonus))
end

function d_wagpunkarena_nexttask()
    TheWorld.components.wagpunk_arena_manager:DebugSkipState()
end

function d_require(file)
    package.loaded[file] = nil
    require(file)
end

function d_mapstatistics(count_cutoff, item_cutoff, density_cutoff)
    count_cutoff = count_cutoff or 200
    item_cutoff = item_cutoff or 200
    density_cutoff = density_cutoff or 100
    local data = {}
    local density = {}
    local items = {}
    local itemsincontainers = 0
    for k, v in pairs(Ents) do
        data[v.prefab or "UNKNOWN"] = (data[v.prefab or "UNKNOWN"] or 0) + 1
        if v.Transform then
            local x, y, z = v.Transform:GetWorldPosition()
            local gx, gz = math.floor(x / TILE_SCALE), math.floor(z / TILE_SCALE)
            density[gx] = density[gx] or {}
            density[gx][gz] = (density[gx][gz] or 0) + 1
            if v.components.inventoryitem then
                items[v.prefab or "UNKNOWN"] = (items[v.prefab or "UNKNOWN"] or 0) + 1
                if v.components.inventoryitem.owner then
                    itemsincontainers = itemsincontainers + 1
                end
            end
            if v.components.unwrappable and v.components.unwrappable.itemdata then
                for _, v in ipairs(v.components.unwrappable.itemdata) do
                    items[v.prefab or "UNKNOWN"] = (items[v.prefab or "UNKNOWN"] or 0) + 1
                end
            end
        end
    end
    local sort = {}
    for k, v in pairs(data) do
        table.insert(sort, {prefab = k, count = v,})
    end
    local itemsort = {}
    for k, v in pairs(items) do
        table.insert(itemsort, {prefab = k, count = v,})
    end
    local function sorter(a, b)
        if a.count == b.count then
            return a.prefab < b.prefab
        end
        return a.count < b.count
    end
    table.sort(sort, sorter)
    table.sort(itemsort, sorter)
    print("------------------")
    print("- Map Statistics -")
    print("------------------")
    print("Most prefabs:")
    local total = 0
    for _, v in ipairs(sort) do
        if v.count >= count_cutoff then
            print(v.prefab, v.count)
        end
        total = total + v.count
    end
    print("- Total:", total)
    print("------------------")
    print("Most items:")
    total = 0
    for _, v in ipairs(itemsort) do
        if v.count >= item_cutoff then
            print(v.prefab, v.count)
        end
        total = total + v.count
    end
    print("- Total:", total)
    print("- In containers:", itemsincontainers)
    print("------------------")
    print("High density spots")
    total = 0
    for gx, gzd in pairs(density) do
        for gz, count in pairs(gzd) do
            if count >= density_cutoff then
                total = total + 1
                print(string.format("%.0f 0 %.0f", gx, gz))
            end
        end
    end
    print("- Total:", total)
    print("------------------")
end

local function _DamageListenerFn(inst, data)
    if data.damage ~= nil then
        inst._damage_count = inst._damage_count + data.damage
    end
end

function d_testdps(time, target)
    target = target or ConsoleWorldEntityUnderMouse()
    time = time or 5

    print(string.format("Starting DPS test for: %s, time: %2.2f", tostring(target), time))

    if target._dpstesttask ~= nil then
        target._dpstesttask:Cancel()
        target._dpstesttask = nil

        target:RemoveEventCallback("attacked", _DamageListenerFn)
    end

    target._damage_count = 0

    target:ListenForEvent("attacked", _DamageListenerFn)

    target._dpstesttask = target:DoTaskInTime(time, function(inst)
        print(string.format("DPS: %2.2f [%2.2f/%2.2f]", inst._damage_count/time, inst._damage_count, time))

        inst:RemoveEventCallback("attacked", _DamageListenerFn)
        inst._damage_count = nil
        inst._dpstesttask = nil
    end)
end

function d_timeddebugprefab(x, y, z, lifetime, prefab)
    lifetime = lifetime or 7
    prefab = prefab or "log"

    local debug_item = SpawnPrefab(prefab)
    debug_item.Transform:SetPosition(x, y, z)
    debug_item:DoTaskInTime(lifetime, debug_item.Remove)

    return debug_item -- In case you want to do a multcolour or anything else.
end

function d_prizepouch(prefab, nugget_count)
    nugget_count = nugget_count or 0
    prefab = prefab or "redpouch"

    local pouch = SpawnPrefab(prefab)
    if nugget_count > 0 then
        local prize_items = {}
        for _ = 1, nugget_count do
            table.insert(prize_items, SpawnPrefab("lucky_goldnugget"))
        end
        pouch.components.unwrappable:WrapItems(prize_items)
        for _, prize_item in ipairs(prize_items) do
            prize_item:Remove()
        end
    end

    pouch.Transform:SetPosition(ConsoleWorldPosition():Get())
end

function d_boatracepointers()
    local spawning_list = {}
    for _ = 1, 8 do
        table.insert(spawning_list, "boatrace_checkpoint_indicator")
    end

    local index_counter = 1
    d_spawnlist(spawning_list, 4, function(pointer)
        pointer._index = index_counter
        pointer.AnimState:OverrideSymbol("pointer_tail_art", "boatrace_checkpoint_indicator", "pointer_tail"..index_counter)
        index_counter = index_counter + 1
    end)
end

function d_testsound(soundpath, loopname, volume)
	local soundemitter =
		(c_sel() and c_sel().SoundEmitter) or
		(ThePlayer and ThePlayer.SoundEmitter) or
		(AllPlayers[1] and AllPlayers[1].SoundEmitter) or
		nil

	if soundemitter then
		soundemitter:PlaySound(soundpath, loopname, volume)
	end
end

function d_stopsound(loopname)
	local soundemitter =
		(c_sel() and c_sel().SoundEmitter) or
		(ThePlayer and ThePlayer.SoundEmitter) or
		(AllPlayers[1] and AllPlayers[1].SoundEmitter) or
		nil

	if soundemitter then
		soundemitter:KillSound(loopname)
	end
end

function d_spell(spellnum, item)
	item = item or c_sel()
	item.components.spellbook:SelectSpell(spellnum)
	item.components.spellbook.items[spellnum].execute(item)
end

function d_itemwithshadowmimic(item_prefab)
    local mimic_worldcomponent = TheWorld.components.shadowthrall_mimics
    if not mimic_worldcomponent then return end

    local item = c_spawn(item_prefab)
    item:AddComponent("itemmimic")
end

function d_shadowparasite(host_prefab)
    local host = c_spawn(host_prefab or "bunnyman")
    local mask = SpawnPrefab("shadow_thrall_parasitehat")

    host.components.inventory:GiveItem(mask)
    host.components.inventory:Equip(mask)
end

function d_tweak_floater(size, offset, scale, swap_bank, float_index, swap_data)
    local floater = c_select().components.floater

    if size ~= nil then
        floater:SetSize(size)
    end

    if offset then
        floater:SetVerticalOffset(offset)
    end

    if scale then
        floater:SetScale(scale)
    end

    if swap_bank then
        floater:SetBankSwapOnFloat(swap_bank, float_index, swap_data)
    elseif swap_data then
        floater:SetSwapData(swap_data)
    end

    local scale = floater.xscale == floater.yscale and tostring(floater.xscale) or string.format('{ %s }', table.concat({floater.xscale, floater.yscale, floater.zscale}, ', '))

    print(string.format('MakeInventoryFloatable(inst, "%s", %s, %s, %s, %s, swap_data)', floater.size, tostring(floater.vert_offset), scale, tostring(floater.do_bank_swap), tostring(floater.float_index ~= 1 and floater.float_index or nil)))
end

function d_startlunarhail()
    TheWorld:PushEvent("ms_startlunarhail")
end

function d_testbirdattack()
    local player = ConsoleCommandPlayer()
    local x, y, z = player.Transform:GetWorldPosition()
    local angle = math.random() * TWOPI
    local radius = 25 + math.random() * 5

    local bird = SpawnPrefab("mutatedbird")
    bird.Transform:SetPosition(x + math.cos(angle) * radius, 15, z - math.sin(angle) * radius)
    bird.sg:GoToState("swoop_attack_in", player)
end

function d_testbirdclearhail()
    local inst = c_select()
    if not inst then
        return
    end
    local x, y, z = inst.Transform:GetWorldPosition()
    local angle = math.random() * TWOPI
    local radius = 15 + math.random() * 5

    local bird = SpawnPrefab("mutatedbird")
    bird.Transform:SetPosition(x + math.cos(angle) * radius, 14 + math.random() * 4, z - math.sin(angle) * radius)
    bird:PushBufferedAction(BufferedAction(bird, inst, ACTIONS.REMOVELUNARBUILDUP))
end

function d_spawncentipede(num)
    c_spawn("shadowthrall_centipede_controller").components.centipedebody.num_torso = num or 5
end

function d_movementon()
    local inst = c_select()
    if not inst then
        return
    end

    inst.components.locomotor:WalkForward(true)
end

function d_followplayer()
    local inst = c_select()
    if not inst then
        return
    end

    inst.follow_task = inst:DoPeriodicTask(FRAMES, function() inst:ForceFacePoint(ThePlayer:GetPosition()) end)
end

function d_stopcentipedemovement()
    for k, v in pairs(Ents) do
        if v.HasTag and v:HasTag("shadowthrall_centipede") then
            v.components.locomotor:Stop()
        end
    end
end

local DARK = true
function d_lightworld()
    TheWorld:PushEvent("overrideambientlighting", DARK and Point(1,1,1) or nil)
    DARK = not DARK
end

function d_activatearchives()
    for _, v in pairs(Ents) do
        if v.prefab == "archive_switch" and v.components.trader.enabled then
            local opal = SpawnPrefab("opalpreciousgem")
            v.components.trader:AcceptGift(nil, opal, 1)
            break
        end
    end
end

local function PrintVirtualRoomUsage(name)
    print(string.format("Usage: %s(\"roomsetname\")", name))
    print("Bad roomsetname. Valid roomsetnames:")
    for name, _ in orderedPairs(VIRTUALROOMS) do
        print(name)
    end
end
function d_virtualroom_iterateroom(roomsetname)
    local virtualroomset = TheWorld.components.virtualroommanager.virtualroomsets[roomsetname]
    if not virtualroomset then
        PrintVirtualRoomUsage("d_virtualroom_iterateroom")
        return
    end
    local index = virtualroomset.currentroomindex + 1
    if index > virtualroomset.numberrooms then
        index = 0
    end
    virtualroomset:SetRoom(index)
end

function d_virtualroom_setroom(roomsetname, roomnameorroomindex)
    local virtualroomset = TheWorld.components.virtualroommanager.virtualroomsets[roomsetname]
    if not virtualroomset then
        PrintVirtualRoomUsage("d_virtualroom_setroom")
        return
    end
    virtualroomset:SetRoom(roomnameorroomindex or 0)
end

function d_virtualroom_hotreloadroom(roomsetname)
    local virtualroomset = TheWorld.components.virtualroommanager.virtualroomsets[roomsetname]
    if not virtualroomset then
        PrintVirtualRoomUsage("d_virtualroom_hotreloadroom")
        return
    end
    local roomname = virtualroomset:GetCurrentRoomName()
    virtualroomset:HideRoom(true)
    virtualroomset:LoadRoom(roomname)
end

local function createvirtualroomcontroller(roomsetname, defs)
    local inst = CreateEntity()

    inst:AddTag("CLASSIFIED")
    --[[Non-networked entity]]

    inst.entity:AddTransform()

    inst.persists = false

    local virtualroomset = inst:AddComponent("virtualroomset")
    virtualroomset:DeclareVirtualRoomSetName(roomsetname)
    virtualroomset:SetRoomDefinitions(defs) -- Do last.
    return inst
end

function d_virtualroom_test_newroomset(roomsetname, defs, bb)
    roomsetname = string.upper(roomsetname)
    local virtualroomset = TheWorld.components.virtualroommanager.virtualroomsets[roomsetname]
    if virtualroomset then
        print("That roomsetname already exists, please pick another.")
        return
    end
    if not defs then
        defs = require("prefabs/vaultroom_defs")
        bb = shallowcopy(VIRTUALROOM_BOUNDINGBOXES["VAULT"])
    end
    if not bb then
        print("Missing a bounding box for this.")
        return
    end
    VIRTUALROOMS[roomsetname] = roomsetname
    VIRTUALROOM_BOUNDINGBOXES[roomsetname] = bb
    local x, y, z = TheInput:GetWorldPosition():Get()
    local virtualroomcontroller = createvirtualroomcontroller(roomsetname, defs)
    local cx, cy, cz = TheWorld.Map:GetTileCenterPoint(x, y, z)
    virtualroomcontroller.Transform:SetPosition(cx, cy, cz)
end

function d_virtualroom_printtilelayouts(roomsetname)
    local virtualroomset = TheWorld.components.virtualroommanager.virtualroomsets[roomsetname]
    if not virtualroomset then
        PrintVirtualRoomUsage("d_virtualroom_printtilelayouts")
        return
    end
    virtualroomset.floortilesbatch = shallowcopy(virtualroomset.originalfloortiles)
    virtualroomset:DebugPrintBatch(VIRTUALROOMLOBBY)
    for roomindex = 1, virtualroomset.numberrooms do
        local roomname = virtualroomset.rooms[roomindex].roomname
        virtualroomset.floortilesbatch = shallowcopy(virtualroomset.defs.defaultfloortiles or virtualroomset.originalfloortiles)
        local layout = virtualroomset.defs.layouts[roomname]
        if layout.ApplyFloorTiles then
            layout.ApplyFloorTiles(virtualroomset.inst, virtualroomset)
        end
        virtualroomset:DebugPrintBatch(roomname)
    end
    virtualroomset.floortilesbatch = nil
end

function d_vaultcompasspathing()
    local virtualroomset = TheWorld.components.virtualroommanager:GetVirtualRoomSet(VIRTUALROOMSETS.VAULT)
    if virtualroomset then
        for i = 1, virtualroomset.numberrooms do
            local virtualroom = virtualroomset.rooms[i]
            if virtualroom then
                local roomname = virtualroom.roomname
                local direction = virtualroomset:GetClosestDirectionFromRoomToRoom(roomname, "key1")
                print(roomname, VIRTUALROOMDIRECTIONS_INDEX[direction] or "?")
            end
        end
    end
end

function d_spawnvaultactors()
    c_give("mask_ancient_handmaidhat")

    local wilson = SpawnPrefab("wilson")
    wilson.Transform:SetPosition(c_findnext("charlie_stage").Transform:GetWorldPosition())
    wilson.components.inventory:Equip(SpawnPrefab("mask_ancient_masonhat"))

    wilson = SpawnPrefab("wilson")
    wilson.Transform:SetPosition(c_findnext("charlie_stage").Transform:GetWorldPosition())
    wilson.components.inventory:Equip(SpawnPrefab("mask_ancient_architecthat"))
end

function d_debug_arc_attack_hitbox(arc_span, forward_offset, arc_radius, lifetime)
    local inst = c_select(c_sel(), true)

    DebugArcAttackHitBox(inst, arc_span, forward_offset, arc_radius, lifetime)
end

function d_lunarmutation(corpseprefab, buildid)
    local corpse = c_spawn(corpseprefab)
    corpse:SetNonGestaltCorpse()

    if buildid then
        corpse:SetAltBuild(buildid)
        corpse:SetAltBank(buildid)
    end
end

function d_gestaltmutation(corpseprefab, buildid)
    local corpse = c_spawn(corpseprefab)
    corpse:SetGestaltCorpse()

    if buildid then
        corpse:SetAltBuild(buildid)
        corpse:SetAltBank(buildid)
    end
end

function d_mutatedbuzzardcircler()
    local buzzard = SpawnPrefab("circlingbuzzard_lunar")
    buzzard.components.mutatedbuzzardcircler:SetCircleTarget(ThePlayer)
    buzzard.components.mutatedbuzzardcircler:Start()
    return buzzard
end

local grid
function d_placegridgroupoutline()
    local x, y, z = TheInput:GetWorldPosition():Get()
    grid = grid or SpawnPrefab("gridplacer_group_outline")
    grid:PlaceGridAtPoint(x, y, z)
end

function d_removegridgroupoutline()
    local x, y, z = TheInput:GetWorldPosition():Get()
    grid = grid or SpawnPrefab("gridplacer_group_outline")
    grid:RemoveGridAtPoint(x, y, z)
end

function d_tiles()
    local GroundTiles = require("worldtiledefs")
    local x, y, z = TheInput:GetWorldPosition():Get()
    local tx, ty = TheWorld.Map:GetTileCoordsAtPoint(x, y, z)

    for offx = tx - 1, tx + 11 do
        for offy = ty - 1, ty + GetTableSize(GroundTiles.turf) / 3 do
            TheWorld.Map:SetTile(offx, offy, WORLD_TILES.IMPASSABLE)
        end
    end
    --
    local offx, offy = 0, 0
    for k in pairs(GroundTiles.turf) do
        TheWorld.Map:SetTile(tx + offx, ty + offy, k)
        offx = offx + 2
        if offx > 10 then
            offx = 0
            offy = offy + 2
        end
    end
end

function d_getmigrationpopulation(migrator_type)
    local migrationpopulations = TheWorld.components.migrationmanager:Debug_GetMigrationPopulations()
    if migrationpopulations[migrator_type] then
        return migrationpopulations[migrator_type].populations
    end
end

function d_hidehovertext()
	local controls = ThePlayer and ThePlayer.HUD and ThePlayer.HUD.controls
	local hover = controls and controls.hover
	if hover then
		hover.forcehide = true
		hover:Hide()

		--in case we are unforcehidden, like coming out of mapscreen
		if not hover._d_forcehide then
			hover._d_forcehide = true
			local _onshow = hover.OnShow
			hover.OnShow = function(hover)
				_onshow(hover)
				hover.forcehide = true
				hover:Hide()
			end
		end
	end
	if controls then
		if controls.playeractionhint then
			controls.playeractionhint.text:Hide()
		end
		if controls.playeractionhint_itemhighlight then
			controls.playeractionhint_itemhighlight.text:Hide()
		end
		if controls.attackhint then
			controls.attackhint.text:Hide()
		end
		if controls.groundactionhint then
			controls.groundactionhint.text:Hide()
		end
	end
end

function d_notalking()
	for _, v in ipairs(AllPlayers) do
		v.components.talker:IgnoreAll("d_notalking")
	end
end

----------------------------------------------------------------------------------------------------------------------
-- Scan Layout Tool
-- Interactive area scanner that exports Tiled .tmx files.
--
-- Usage:
--   d_scanlayout() - Enter selection mode. Click to set corners.
----------------------------------------------------------------------------------------------------------------------

local _scanlayout_state = nil
local _scanlayout_tile_to_gid = nil

local SCANLAYOUT_HIGHLIGHT = {0.1, 0.1, 1, 0}
local SCANLAYOUT_IGNORE_TAGS = { "locomotor", "NOCLICK", "FX", "DECOR", "placer" }
local SCANLAYOUT_SAVE_DIR = ""

local GRID_NEIGHBORS = {
    {dx = -1, dz =  0, dir = "s"},
    {dx =  1, dz =  0, dir = "n"},
    {dx =  0, dz = -1, dir = "e"},
    {dx =  0, dz =  1, dir = "w"},
}
local GRID_OPPOSITE = { n = "s", s = "n", e = "w", w = "e" }

local function _grid_update_art_at_coords(inst, tx, tz)
    local placer = inst.outline_grid:GetDataAtPoint(tx, tz)

    for _, n in ipairs(GRID_NEIGHBORS) do
        local nplacer = inst.outline_grid:GetDataAtPoint(tx + n.dx, tz + n.dz)
    
        if nplacer ~= nil then
            if placer ~= nil then
                placer.AnimState:Hide(n.dir)
            else
                nplacer.AnimState:Show(GRID_OPPOSITE[n.dir])
            end
        end
    end
end

local function _grid_place(inst, tx, tz)
    local index = inst.outline_grid:GetIndex(tx, tz)

    if inst.outline_grid:GetDataAtIndex(index) then
        return
    end

    local placer = SpawnPrefab("gridplacer")
    placer.Transform:SetPosition(TheWorld.Map:GetTileCenterPoint(tx, tz))

    inst.outline_grid:SetDataAtIndex(index, placer)
    _grid_update_art_at_coords(inst, tx, tz)
end

local function _grid_remove(inst, tx, tz)
    local index = inst.outline_grid:GetIndex(tx, tz)
    local placer = inst.outline_grid:GetDataAtIndex(index)

    if placer == nil then
        return
    end

    placer:Remove()
    inst.outline_grid:SetDataAtIndex(index, nil)
    _grid_update_art_at_coords(inst, tx, tz)
end

local function _grid_highlight(inst)
    for index in pairs(inst.outline_grid.grid) do
        inst.outline_grid:GetDataAtIndex(index).AnimState:SetMultColour(0.5, 0.5, 1, 1)
    end
end

local function _grid_on_remove(inst)
    for index in pairs(inst.outline_grid.grid) do
        inst.outline_grid:GetDataAtIndex(index):Remove()
    end

    inst.outline_grid = nil
end

local function _create_grid_group_outline()
    local inst = CreateEntity()

    inst.entity:AddTransform()
    inst.entity:SetCanSleep(false)

    inst:AddTag("NOCLICK")
    inst:AddTag("placer")

    inst.persists = false

    inst.outline_grid = DataGrid(TheWorld.Map:GetSize())

    inst.OnRemoveEntity = _grid_on_remove

    inst.PlaceGrid = _grid_place
    inst.RemoveGrid = _grid_remove
    inst.Highlight = _grid_highlight

    return inst
end

local function _scanlayout_get_ground_types()
    return require("map/static_layout").GROUND_TYPES
end

local function _scanlayout_get_tile_to_gid()
    if not _scanlayout_tile_to_gid then
        _scanlayout_tile_to_gid = {}
        for gid, tile_id in ipairs(_scanlayout_get_ground_types()) do
            if tile_id ~= nil then
                _scanlayout_tile_to_gid[tile_id] = gid
            end
        end
    end
    return _scanlayout_tile_to_gid
end

local function _scanlayout_is_scannable(ent)
    return ent.prefab and ent ~= ThePlayer and not ent:HasAnyTag(SCANLAYOUT_IGNORE_TAGS)
end

local function _scanlayout_collect_entities(bounds)
    local map = TheWorld.Map
    local seen = {}
    local entities = {}

    for gx = bounds.min_tx, bounds.max_tx do
        for gz = bounds.min_tz, bounds.max_tz do
            local cx, _, cz = map:GetTileCenterPoint(gx, gz)
            for _, ent in ipairs(map:GetEntitiesOnTileAtPoint(cx, 0, cz)) do
                if not seen[ent.GUID] and _scanlayout_is_scannable(ent) then
                    seen[ent.GUID] = true
                    entities[#entities + 1] = ent
                end
            end
        end
    end

    return entities
end

local function _scanlayout_unhighlight_ents(state)
    if not state.highlighted then
        return
    end

    for _, ent in pairs(state.highlighted) do
        if ent:IsValid() and ent.AnimState then
            ent.AnimState:SetAddColour(0, 0, 0, 0)
        end
    end

    state.highlighted = {}
end

local function _scanlayout_highlight_area(state)
    _scanlayout_unhighlight_ents(state)

    if not state.bounds then
        return
    end

    state.highlighted = {}

    for _, ent in ipairs(_scanlayout_collect_entities(state.bounds)) do
        state.highlighted[ent.GUID] = ent
        if ent.AnimState then
            ent.AnimState:SetAddColour(unpack(SCANLAYOUT_HIGHLIGHT))
        end
    end
end

local function _scanlayout_rebuild_outline(state, min_tx, min_tz, max_tx, max_tz, highlight)
    if state.outline then
        state.outline:Remove()
    end

    state.outline = _create_grid_group_outline()

    state.bounds = {
        min_tx = min_tx, max_tx = max_tx,
        min_tz = min_tz, max_tz = max_tz,
        tiles_w = max_tx - min_tx + 1,
        tiles_h = max_tz - min_tz + 1,
    }

    for x = min_tx, max_tx do
        for z = min_tz, max_tz do
            state.outline:PlaceGrid(x, z)
        end
    end

    if highlight then
        state.outline:Highlight()
    end
end

local function _scanlayout_square_bounds(c1_tx, c1_tz, tx, tz)
    local dx = tx - c1_tx
    local dz = tz - c1_tz
    local side = math.max(math.abs(dx), math.abs(dz))
    local end_tx = c1_tx + side * (dx >= 0 and 1 or -1)
    local end_tz = c1_tz + side * (dz >= 0 and 1 or -1)

    return math.min(c1_tx, end_tx), math.min(c1_tz, end_tz),
           math.max(c1_tx, end_tx), math.max(c1_tz, end_tz)
end

local function _scanlayout_stop_handlers(state)
    if state.update_task then
        state.update_task:Cancel()
        state.update_task = nil
    end

    ThePlayer.components.playeractionpicker.rightclickoverride = nil
end

local function _scanlayout_build_tmx(tmx_w, tmx_h, tile_data, objects)
    local lines = {
        '<?xml version="1.0" encoding="UTF-8"?>',
        string.format('<map version="1.0" orientation="orthogonal" width="%d" height="%d" tilewidth="16" tileheight="16">', tmx_w, tmx_h),
        ' <tileset firstgid="1" name="tiles" tilewidth="64" tileheight="64">',
        '  <image source="../../../tools/tiled/dont_starve/tiles.png" width="512" height="1024"/>',
        ' </tileset>',
        string.format(' <layer name="BG_TILES" width="%d" height="%d">', tmx_w, tmx_h),
        '  <data encoding="csv">',
    }

    for row = 0, tmx_h - 1 do
        local row_vals = {}
        for col = 0, tmx_w - 1 do
            row_vals[#row_vals + 1] = tostring(tile_data[row * tmx_w + col + 1])
        end
        local line = table.concat(row_vals, ",")
        if row < tmx_h - 1 then
            line = line .. ","
        end
        lines[#lines + 1] = line
    end

    lines[#lines + 1] = '  </data>'
    lines[#lines + 1] = ' </layer>'
    lines[#lines + 1] = string.format(' <objectgroup name="FG_OBJECTS" width="%d" height="%d">', tmx_w, tmx_h)

    for _, obj in ipairs(objects) do
        lines[#lines + 1] = string.format('  <object type="%s" x="%d" y="%d"/>', obj.type, obj.x, obj.y)
    end

    lines[#lines + 1] = ' </objectgroup>'
    lines[#lines + 1] = '</map>'

    return table.concat(lines, "\n")
end

local function _scanlayout_show_export_popup()
    local Screen = require "widgets/screen"
    local Widget = require "widgets/widget"
    local Image = require "widgets/image"
    local TextEdit = require "widgets/textedit"
    local Text = require "widgets/text"
    local TEMPLATES = require "widgets/redux/templates"

    local PANEL_W = 480
    local PANEL_H = 230

    local ScanLayoutExportScreen = Class(Screen, function(self)
        Screen._ctor(self, "ScanLayoutExportScreen")

        -- Darken background
        self.black = self:AddChild(Image("images/global.xml", "square.tex"))
        self.black:SetVRegPoint(ANCHOR_MIDDLE)
        self.black:SetHRegPoint(ANCHOR_MIDDLE)
        self.black:SetVAnchor(ANCHOR_MIDDLE)
        self.black:SetHAnchor(ANCHOR_MIDDLE)
        self.black:SetScaleMode(SCALEMODE_FILLSCREEN)
        self.black:SetTint(0, 0, 0, .75)

        self.proot = self:AddChild(Widget("ROOT"))
        self.proot:SetVAnchor(ANCHOR_MIDDLE)
        self.proot:SetHAnchor(ANCHOR_MIDDLE)
        self.proot:SetPosition(0, 0, 0)
        self.proot:SetScaleMode(SCALEMODE_PROPORTIONAL)

        self.bg = self.proot:AddChild(Image(CRAFTING_ATLAS, "backing.tex"))
        self.bg:SetVRegPoint(ANCHOR_MIDDLE)
        self.bg:SetHRegPoint(ANCHOR_MIDDLE)
        self.bg:ScaleToSize(PANEL_W, PANEL_H)
        self.bg:SetTint(1, 1, 1, 0.95)

        self.border_top = self.proot:AddChild(Image(CRAFTING_ATLAS, "top.tex"))
        self.border_top:SetPosition(0, PANEL_H / 2, 0)
        self.border_top:ScaleToSize(PANEL_W + 6, 10)

        self.border_bottom = self.proot:AddChild(Image(CRAFTING_ATLAS, "bottom.tex"))
        self.border_bottom:SetPosition(0, -PANEL_H / 2, 0)
        self.border_bottom:ScaleToSize(PANEL_W + 6, 10)

        self.border_left = self.proot:AddChild(Image(CRAFTING_ATLAS, "side.tex"))
        self.border_left:SetPosition(-PANEL_W / 2, 0, 0)
        self.border_left:ScaleToSize(6, PANEL_H)

        self.border_right = self.proot:AddChild(Image(CRAFTING_ATLAS, "side.tex"))
        self.border_right:SetPosition(PANEL_W / 2, 0, 0)
        self.border_right:ScaleToSize(6, PANEL_H)

        self.divider = self.proot:AddChild(Image(CRAFTING_ATLAS, "horizontal_bar.tex"))
        self.divider:SetPosition(0, 52, 0)
        self.divider:ScaleToSize(PANEL_W - 20, 3)
        self.divider:SetTint(1, 1, 1, 0.5)

        -- Title
        self.title = self.proot:AddChild(Text(CHATFONT, 38))
        self.title:SetPosition(0, 75, 0)
        self.title:SetColour(215/255, 210/255, 157/255, 1)
        self.title:SetString("Export Selection")

        -- Path label
        self.path_label = self.proot:AddChild(Text(CHATFONT, 18))
        self.path_label:SetPosition(0, 38, 0)
        self.path_label:SetColour(0.6, 0.6, 0.5, 1)
        self.path_label:SetString("Saving to: " .. SCANLAYOUT_SAVE_DIR)

        local edit_width = 380
        local edit_height = 40

        self.edit_bg = self.proot:AddChild(Image("images/global_redux.xml", "textbox3_gold_normal.tex"))
        self.edit_bg:SetPosition(0, -5, 0)
        self.edit_bg:ScaleToSize(edit_width + 20, edit_height)

        self.name_edit = self.proot:AddChild(TextEdit(CHATFONT, 22, "", {.1, .1, .1, 1}))
        self.name_edit:SetPosition(0, -5, 0)
        self.name_edit:SetRegionSize(edit_width - 10, edit_height)
        self.name_edit:SetHAlign(ANCHOR_LEFT)
        self.name_edit:SetFocusedImage(self.edit_bg, "images/global_redux.xml", "textbox3_gold_normal.tex", "textbox3_gold_hover.tex", "textbox3_gold_focus.tex")
        self.name_edit:SetTextLengthLimit(128)
        self.name_edit:SetIdleTextColour(.1, .1, .1, 1)
        self.name_edit:SetEditTextColour(.1, .1, .1, 1)
        self.name_edit:SetForceEdit(true)
        self.name_edit:SetString("")
        self.name_edit.OnTextEntered = function() self:DoExport() end

        local btn_w, btn_h = 170, 45

        self.save_btn = self.proot:AddChild(TEMPLATES.StandardButton(function() self:DoExport() end, "Save", {btn_w, btn_h}))
        self.save_btn:SetPosition(-95, -60, 0)

        self.cancel_btn = self.proot:AddChild(TEMPLATES.StandardButton(function() self:Close() end, "Cancel", {btn_w, btn_h}))
        self.cancel_btn:SetPosition(95, -60, 0)

        self.default_focus = self.name_edit
    end)

    function ScanLayoutExportScreen:OnBecomeActive()
        ScanLayoutExportScreen._base.OnBecomeActive(self)
        self.name_edit:SetFocus()
        self.name_edit:SetEditing(true)
    end

    function ScanLayoutExportScreen:OnRawKey(key, down)
        if ScanLayoutExportScreen._base.OnRawKey(self, key, down) then return true end
        return false
    end

    function ScanLayoutExportScreen:OnControl(control, down)
        if ScanLayoutExportScreen._base.OnControl(self, control, down) then return true end
        if control == CONTROL_CANCEL and not down then
            self:Close()
            return true
        end
    end

    function ScanLayoutExportScreen:DoExport()
        d_scanlayout_export(self.name_edit:GetString())
        self:Close()
    end

    function ScanLayoutExportScreen:Close()
        TheInput:EnableDebugToggle(true)

        d_scanlayout_clear()

        TheFrontEnd:PopScreen(self)
    end

    TheInput:EnableDebugToggle(false)
    TheFrontEnd:PushScreen(ScanLayoutExportScreen())
end

function d_scanlayout_clear()
    if not _scanlayout_state then
        return
    end

    _scanlayout_stop_handlers(_scanlayout_state)
    _scanlayout_unhighlight_ents(_scanlayout_state)

    if _scanlayout_state.outline then
        _scanlayout_state.outline:Remove()
    end

    _scanlayout_state = nil
end

function d_scanlayout()
    -- If already selecting, cancel
    if _scanlayout_state and not _scanlayout_state.done then
        d_scanlayout_clear()
        print("ScanLayout: Cancelled.")
        return
    end

    d_scanlayout_clear()

    local state = {
        phase = "pick_first",   -- pick_first -> pick_second -> done
        corner1 = nil,
        last_tx = nil,
        last_tz = nil,
        outline = nil,
        bounds = nil,
        highlighted = {},
        done = false,
    }
    _scanlayout_state = state

    local map = TheWorld.Map

    state.update_task = TheWorld:DoPeriodicTask(0, function()
        if state.done then
            return
        end

        local pos = TheInput:GetWorldPosition()
        local tx, tz = map:GetTileCoordsAtPoint(pos:Get())
        if tx == state.last_tx and tz == state.last_tz then return end
        state.last_tx, state.last_tz = tx, tz

        if state.phase == "pick_first" then
            _scanlayout_rebuild_outline(state, tx, tz, tx, tz)
        elseif state.phase == "pick_second" then
            local c1 = state.corner1
            local min_tx, min_tz, max_tx, max_tz = _scanlayout_square_bounds(c1.tx, c1.tz, tx, tz)
            _scanlayout_unhighlight_ents(state)
            _scanlayout_rebuild_outline(state, min_tx, min_tz, max_tx, max_tz)
            _scanlayout_highlight_area(state)
        end
    end)

    local ap = ThePlayer.components.playeractionpicker

    local scanlayout_action = Action({}, 0, true)
    scanlayout_action.id = "SCANLAYOUT"
    scanlayout_action.instant = true
    scanlayout_action.stroverridefn = function()
        return state.phase == "pick_first" and "Start Selection" or "End Selection"
    end
    scanlayout_action.fn = function(act)
        if state.done then return true end

        local pos = act:GetActionPoint() or TheInput:GetWorldPosition()
        local tx, tz = map:GetTileCoordsAtPoint(pos:Get())

        if state.phase == "pick_first" then
            state.corner1 = {tx = tx, tz = tz}
            state.phase = "pick_second"

        elseif state.phase == "pick_second" then
            local c1 = state.corner1
            local min_tx, min_tz, max_tx, max_tz = _scanlayout_square_bounds(c1.tx, c1.tz, tx, tz)

            _scanlayout_stop_handlers(state)
            _scanlayout_rebuild_outline(state, min_tx, min_tz, max_tx, max_tz, true)
            _scanlayout_highlight_area(state)

            state.done = true
            print(string.format("ScanLayout: %dx%d area selected.", state.bounds.tiles_w, state.bounds.tiles_h))
            _scanlayout_show_export_popup()
        end
        return true
    end

    ap.rightclickoverride = function(inst, target, position)
        if not state.done then
            return { BufferedAction(inst, nil, scanlayout_action, nil, position) }
        end

        return {}
    end
end

function d_scanlayout_export(filename)
    if not _scanlayout_state or not _scanlayout_state.bounds then
        print("ScanLayout: No area selected. Run d_scanlayout() first.")
        return
    end

    filename = filename or "scanlayout_export"

    local map = TheWorld.Map
    local b = _scanlayout_state.bounds
    local tilefactor = TILE_SCALE
    local tile_to_gid = _scanlayout_get_tile_to_gid()

    local tmx_w = b.tiles_w * tilefactor
    local tmx_h = b.tiles_h * tilefactor

    -- Build tile layer data
    local tile_data = {}
    for i = 1, tmx_w * tmx_h do
        tile_data[i] = 0
    end

    for row = 0, b.tiles_h - 1 do
        for col = 0, b.tiles_w - 1 do
            local tile_type = map:GetTile(b.min_tx + col, b.min_tz + row)
            local gid = tile_to_gid[tile_type] or 0
            local tmx_row = row * tilefactor + (tilefactor - 1)
            local tmx_col = col * tilefactor
            tile_data[tmx_row * tmx_w + tmx_col + 1] = gid
        end
    end

    -- Compute world-to-TMX coordinate transform
    local left_wx, _, left_wz = map:GetTileCenterPoint(b.min_tx, b.min_tz)
    local right_wx, _, right_wz = map:GetTileCenterPoint(b.max_tx, b.max_tz)
    local center_x = (left_wx + right_wx) / 2
    local center_z = (left_wz + right_wz) / 2
    local tmx_center_px = tmx_w * 16 / 2
    local tmx_center_py = tmx_h * 16 / 2

    -- Collect entity objects
    local objects = {}
    for _, ent in ipairs(_scanlayout_collect_entities(b)) do
        local wx, _, wz = ent.Transform:GetWorldPosition()
        objects[#objects + 1] = {
            type = ent.prefab,
            x = math.floor((wx - center_x) / TILE_SCALE * 64 + tmx_center_px + 0.5),
            y = math.floor((wz - center_z) / TILE_SCALE * 64 + tmx_center_py + 0.5),
        }
    end

    -- Write TMX file
    local save_path = SCANLAYOUT_SAVE_DIR .. filename .. ".tmx"
    local f = io.open(save_path, "w")
    if f then
        f:write(_scanlayout_build_tmx(tmx_w, tmx_h, tile_data, objects))
        f:close()
        print(string.format("ScanLayout: Exported to '%s'", save_path))
    else
        print(string.format("ScanLayout: Failed to write '%s'", save_path))
    end

    return save_path
end

local TrapFumaroleUtil = require("prefabs/trap_fumarole_util")
function d_spawnfumarolehash()
    local inst = CreateEntity()
    --[[Non-networked entity]]
    inst.entity:SetCanSleep(false)
    inst.persists = false

    inst.entity:AddTransform()
    inst.entity:AddAnimState()

    inst:AddTag("CLASSIFIED")
    inst:AddTag("NOCLICK")

    inst.AnimState:SetBank("trap_fumarole_ground_fx")
    inst.AnimState:SetBuild("trap_fumarole_ground_fx")
    inst.AnimState:PlayAnimation("ember"..math.random(4).."_ground")
    inst.AnimState:SetOrientation(ANIM_ORIENTATION.OnGround)
	inst.AnimState:SetLayer(LAYER_BACKGROUND)
	inst.AnimState:SetSortOrder(0)

    inst.Transform:SetPosition(TrapFumaroleUtil.GetTrapCenterPoint(TheInput:GetWorldPosition():Get()))

    return inst
end

function d_golfteleport()
    local inst = c_sel()
    if not inst or not EntityScript.is_instance(inst) then
        print("d_golfteleport needs c_sel() to be an inst!")
        return
    end
    local x, y, z = ConsoleWorldPosition():Get()
    x, z = math.floor(x + 0.5), math.floor(z + 0.5)
    if inst.Physics ~= nil then
        inst.Physics:Teleport(x, y, z)
    else
        inst.Transform:SetPosition(x, y, z)
    end
end

function d_resetfuelweavernpc()
    if TheWorld.components.stalkermanager then
        TheWorld.components.stalkermanager:Debug_ResetData()
    end
end

function d_bossripple()
    local duration = 0.8 -- seconds; both inner and outer radius grow to their max over this duration

    local screen_w, screen_h = TheSim:GetScreenSize()
    local aspect_ratio = screen_w / screen_h
    local mouse_pos = TheInput:GetScreenPosition() -- raw pixel coords, same origin/orientation as TheSim:GetScreenPos() used elsewhere for this shader's UV points -- no flip needed
    local mouse_u, mouse_v = mouse_pos.x / screen_w, mouse_pos.y / screen_h

    local guid = GetNextVisualEffectGUID()
    local scale = 1.0

    StartStaticThread(function()
        local start_time = GetTime()
        while true do
            local linear_t = math.min((GetTime() - start_time) / duration, 1)

            local inner_radius, outer_radius, ring_width_inner, ring_width_outer, spacing_power, inner_fade_amount, strength, ring_count, phase = Effect_BossRipple(linear_t, scale)

            local pushed = PushRingDistortion(guid, mouse_u, mouse_v, mouse_u, mouse_v, aspect_ratio,
                inner_radius, outer_radius, ring_width_inner, ring_width_outer,
                spacing_power, inner_fade_amount, strength,
                ring_count, phase)
            if not pushed or linear_t >= 1 then
                break
            end
            Yield()
        end
        ClearRingDistortion(guid)
    end)
end

function d_charliearena_nextstate()
    local gate = c_findnext("atrium_gate")
    if not gate then
        local charlie_boss = c_findnext("charlie_boss")
        if charlie_boss then
            charlie_boss.components.health:Kill()
        end
    else
        if gate.components.charliecutscene and not gate.components.charliecutscene:IsGateRepaired() then
            gate.components.charliecutscene:RepairGate()
        end

        if not gate:IsVaultKeySocketed() then
            gate:SocketVaultKey(true)
        end

        if gate.components.trader.enabled then
            gate:OnKeyGiven()
        end

        if gate:GetRitualState() == gate.RITUAL_STATES.ENABLED then
            local organs = {
                "atrium_ritual_organ_bat",
                "atrium_ritual_organ_rocky",
                "atrium_ritual_organ_worm",
            }
            for i = 1, 3 do
                local marking = gate.components.entitytracker:GetEntity("ritualmarking"..tostring(i))
                if marking then
                    SpawnPrefab(organs[i]).Transform:SetPosition(marking.Transform:GetWorldPosition())
                end
            end
        else
            local nextstate = gate:GetRitualState() + 1
            if nextstate > gate.RITUAL_STATES.SUMMONED then
                nextstate = gate.RITUAL_STATES.ENABLED
            end
            gate:SetRitualState(nextstate)
        end
    end
end

function d_checkspecialevents()
    for codename, eventname in pairs(SPECIAL_EVENTS) do
        if IsSpecialEventActive(eventname) then
            print("Special event is active:", codename, eventname)
        end
    end
end

function d_spawnitemswithskins(releasegroup)
    local userid = ThePlayer and ThePlayer.userid or nil
    if not userid then
        print("Err: You need to be in the world with a userid before this can work.")
        return
    end

    if not releasegroup then
        releasegroup = require("versioning_skins").VERSION
    end
    
    local BADITEMSTOSPAWN = {
        ["boat"] = true,
        ["boat_grass"] = true,
        ["webber_beard"] = true,
        ["wilson_beard"] = true,
    }
    for _, character in ipairs(DST_CHARACTERLIST) do
        BADITEMSTOSPAWN[character] = true
    end

    local x, y, z = ThePlayer.Transform:GetWorldPosition()
    local padding = 0.5
    local MAXBBCHECK = 10
    for prefab, skins in orderedPairs(GetPrefabSkinsForReleaseGroup(releasegroup)) do
        if not BADITEMSTOSPAWN[prefab] then
            local ent = SpawnPrefab(prefab)
            if not ent.AnimState then
                print("Skipping ent without an AnimState:", ent)
                ent:Remove()
            else
                local x1, y1, x2, y2 = ent.AnimState:GetVisualBB()
                if math.abs(x1) > MAXBBCHECK or math.abs(x2) > MAXBBCHECK then
                    print("Bad GetVisualBB for prefab:", prefab, x1, y1, x2, y2)
                    x1, y1, x2, y2 = -1, 1, -1, 1
                end
                local width = x2 - x1
                x = x - x1
                ent.Transform:SetPosition(x, y, z)
                for i, skin in ipairs(skins) do
                    ent = SpawnPrefab(prefab, skin, nil, userid)
                    ent.Transform:SetPosition(x, y, z - i * (width + padding))
                end
                x = x + x2 + padding
            end
        end
    end
end
