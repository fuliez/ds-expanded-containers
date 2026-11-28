local Vector3 = GLOBAL.Vector3
local GetWorld = GLOBAL.GetWorld
local SpawnPrefab = GLOBAL.SpawnPrefab
local TUNING = GLOBAL.TUNING
local FRAMES = GLOBAL.FRAMES

-- 读取布尔配置项（兼容 nil 回退默认值）
local function GetBoolConfig(name, default_val)
    local val = GetModConfigData(name)
    if val == nil then
        return default_val
    end
    return val == true
end

local CFG_TREASURECHEST  = GetBoolConfig("treasurechest", true)
local CFG_ICEBOX         = GetBoolConfig("icebox", true)
local CFG_DRAGONFLYCHEST = GetBoolConfig("dragonflychest", false)
local CFG_WATERCHEST     = GetBoolConfig("waterchest", false)
local CFG_CORKCHEST      = GetBoolConfig("corkchest", false)
local CFG_ROOTTRUNK      = GetBoolConfig("roottrunk", false)
local CFG_WILD_CHESTS    = GetBoolConfig("wild_chests", false)
local CFG_CHESTER        = GetBoolConfig("chester", false)
local CFG_PACKIM         = GetBoolConfig("packim", false)
local CFG_RO_BIN         = GetBoolConfig("ro_bin", false)

-- ============================================================================
-- 1. 通用网格槽位与布局预设（居中对齐，保留原版开合动画）
-- ============================================================================
local function BuildGridSlotPos(cols, rows, step)
    local slots = {}
    local half_x = (cols - 1) * 0.5
    local half_y = (rows - 1) * 0.5
    for row = 0, rows - 1 do
        local y = (half_y - row) * step
        for col = 0, cols - 1 do
            local x = (col - half_x) * step
            table.insert(slots, Vector3(x, y, 0))
        end
    end
    return slots
end

-- 原版 3×3 (9格) → 4×4 (16格)
local PRESET_4X4 = {
    slotpos = BuildGridSlotPos(4, 4, 75),
    animbank = "ui_chest_3x3",
    animbuild = "ui_chest_3x3",
    widgetpos = Vector3(0, 220, 0),
    widgetpos_controller = Vector3(0, 220, 0),
    side_align_tip = 195,
    bg_scale_x = 1.30,
    bg_scale_y = 1.30,
}

-- 原版 3×4 (12格) → 4×5 (20格)
local PRESET_4X5 = {
    slotpos = BuildGridSlotPos(4, 5, 75),
    animbank = "ui_chester_shadow_3x4",
    animbuild = "ui_chester_shadow_3x4",
    widgetpos = Vector3(0, 245, 0),
    widgetpos_controller = Vector3(0, 245, 0),
    side_align_tip = 195,
    bg_scale_x = 1.34,
    bg_scale_y = 1.25,
}

-- 原版 1×4 (4格，软木桶) → 2×5 (10格)
local PRESET_2X5 = {
    slotpos = BuildGridSlotPos(2, 5, 75),
    animbank = "ui_chest_3x3",
    animbuild = "ui_chest_3x3",
    widgetpos = Vector3(0, 245, 0),
    widgetpos_controller = Vector3(0, 245, 0),
    side_align_tip = 120,
    bg_scale_x = 0.72,
    bg_scale_y = 1.60,
}

-- 跨本体 / RoG / SW / Hamlet 安全调整槽位数（避免本体/RoG 无 skipcheck 触发 assert 崩溃）
local function SafeSetNumSlots(container, new_numslots)
    if container == nil then
        return
    end
    if new_numslots >= (container.numslots or 0) then
        container:SetNumSlots(new_numslots)
    else
        container.numslots = new_numslots
    end
end

-- 为容器应用指定布局预设
local function ApplyContainerPreset(inst, preset)
    if inst == nil or inst.components == nil or inst.components.container == nil then
        return
    end
    local container = inst.components.container
    SafeSetNumSlots(container, #preset.slotpos)
    container.widgetslotpos = preset.slotpos
    container.widgetanimbank = preset.animbank
    container.widgetanimbuild = preset.animbuild
    container.widgetpos = preset.widgetpos
    container.widgetpos_controller = preset.widgetpos_controller
    container.side_align_tip = preset.side_align_tip
    container._ec_bg_scale = { preset.bg_scale_x, preset.bg_scale_y }
end

-- 缩容并安全迁移溢出格子的物品（先尝试放回剩余空位，放不下则安全掉落脚下）
local function ShrinkAndMigrateOverflow(inst, preset)
    if inst == nil or inst.components == nil or inst.components.container == nil then
        return
    end
    local container = inst.components.container
    if container:IsOpen() then
        container:Close()
    end
    local old_num = container:GetNumSlots()
    local new_num = #preset.slotpos
    local overflow = {}

    if old_num > new_num then
        for i = new_num + 1, old_num do
            local item = container:RemoveItemBySlot(i)
            if item ~= nil then
                table.insert(overflow, item)
            end
        end
    end

    ApplyContainerPreset(inst, preset)

    for i = 1, #overflow do
        local item = overflow[i]
        if item ~= nil and item:IsValid() then
            container:GiveItem(item, nil, nil, true)
        end
    end
end

-- 逐格各消耗 1 个指定物品（累计消耗 target_count 个，保留多余堆叠）
local function ConsumeOnePerMatchingSlot(container, prefab_name, target_count)
    local consumed = 0
    local num_slots = container:GetNumSlots()
    for i = 1, num_slots do
        if consumed >= target_count then
            break
        end
        local item = container:GetItemInSlot(i)
        if item ~= nil and item.prefab == prefab_name then
            if item.components.stackable ~= nil and item.components.stackable:StackSize() > 1 then
                item.components.stackable:SetStackSize(item.components.stackable:StackSize() - 1)
            else
                local removed = container:RemoveItemBySlot(i)
                if removed ~= nil then
                    removed:Remove()
                end
            end
            consumed = consumed + 1
        end
    end
    return consumed
end

-- ============================================================================
-- 2. ContainerWidget 背景动画等比缩放 Hook（全 DLC 通用）
--    复用原版 bganim 保留平滑开合动画，同时完美兼容「背包右键整理」空白区右键判定
-- ============================================================================
AddClassPostConstruct("widgets/containerwidget", function(self)
    local old_open = self.Open
    self.Open = function(cw, container, doer, boatwidget)
        old_open(cw, container, doer, boatwidget)
        if cw.bganim ~= nil then
            local cont = container and container.components and container.components.container or nil
            local scale = (not boatwidget) and cont and cont._ec_bg_scale or nil
            if scale ~= nil then
                cw.bganim:SetScale(scale[1], scale[2], 1)
            else
                local hscale = (cw.widgetinfo and cw.widgetinfo.hscale) or 1
                cw.bganim:SetScale(hscale, 1, 1)
            end
        end
    end
end)

-- ============================================================================
-- 3. 常规箱子与冰箱（按配置开关独立注册）
-- ============================================================================
if CFG_TREASURECHEST then
    AddPrefabPostInit("treasurechest", function(inst)
        ApplyContainerPreset(inst, PRESET_4X4)
    end)
end

if CFG_ICEBOX then
    AddPrefabPostInit("icebox", function(inst)
        ApplyContainerPreset(inst, PRESET_4X4)
    end)
end

if CFG_DRAGONFLYCHEST then
    AddPrefabPostInit("dragonflychest", function(inst)
        ApplyContainerPreset(inst, PRESET_4X5)
    end)
end

if CFG_WATERCHEST then
    AddPrefabPostInit("waterchest", function(inst)
        ApplyContainerPreset(inst, PRESET_4X4)
    end)
end

if CFG_CORKCHEST then
    AddPrefabPostInit("corkchest", function(inst)
        ApplyContainerPreset(inst, PRESET_2X5)
    end)
end

-- 哈姆雷特共享树根箱：必须同时扩容隐藏主容器 roottrunk 与实体子箱 roottrunk_child
if CFG_ROOTTRUNK then
    AddPrefabPostInit("roottrunk", function(inst)
        ApplyContainerPreset(inst, PRESET_4X5)
    end)
    AddPrefabPostInit("roottrunk_child", function(inst)
        ApplyContainerPreset(inst, PRESET_4X5)
    end)
end

-- ============================================================================
-- 4. 野外与 Boss 宝箱合集（排除取空即沉的海难章鱼王宝箱 octopuschest）
-- ============================================================================
if CFG_WILD_CHESTS then
    local wild_4x4 = { "pandoraschest", "skullchest", "luggagechest", "krakenchest" }
    for _, prefab in ipairs(wild_4x4) do
        AddPrefabPostInit(prefab, function(inst)
            ApplyContainerPreset(inst, PRESET_4X4)
        end)
    end

    AddPrefabPostInit("minotaurchest", function(inst)
        ApplyContainerPreset(inst, PRESET_4X5)
    end)

    -- 哈姆雷特蜂蜜箱：原版 RefreshAntChestBuild 硬编码仅扫描 1..9 格，补全全槽位扫描
    local function RefreshAntChestBuildAllSlots(inst)
        if inst == nil or inst.components == nil or inst.components.container == nil then
            return
        end
        local container = inst.components.container
        local contains_honey = false
        local contains_nectar = false

        for i = 1, container:GetNumSlots() do
            local item = container:GetItemInSlot(i)
            if item ~= nil then
                if item.prefab == "honey" then
                    contains_honey = true
                elseif item.prefab == "nectar_pod" then
                    contains_nectar = true
                end
            end
        end

        if contains_honey then
            inst.AnimState:SetBuild("ant_chest_honey_build")
            if inst.MiniMapEntity then
                inst.MiniMapEntity:SetIcon("ant_chest_honey.png")
            end
        elseif contains_nectar then
            inst.AnimState:SetBuild("ant_chest_nectar_build")
            if inst.MiniMapEntity then
                inst.MiniMapEntity:SetIcon("ant_chest_nectar.png")
            end
        else
            inst.AnimState:SetBuild("ant_chest")
            if inst.MiniMapEntity then
                inst.MiniMapEntity:SetIcon("ant_chest.png")
            end
        end
    end

    AddPrefabPostInit("antchest", function(inst)
        ApplyContainerPreset(inst, PRESET_4X4)
        inst:ListenForEvent("itemget", function() RefreshAntChestBuildAllSlots(inst) end)
        inst:ListenForEvent("itemlose", function() RefreshAntChestBuildAllSlots(inst) end)
        inst:DoTaskInTime(0.05, RefreshAntChestBuildAllSlots)
    end)
end

-- ============================================================================
-- 5. 切斯特（chester）：普通/冰切 4×4，暗影切斯特 4×5
--    • 保持原版 9 格升级成本（满月夜晚，箱内全为蓝宝石或梦魇燃料且占满至少 9 格，无杂物）
--    • 升级仅消耗 9 个对应材料（每格扣 1 个），放满 16 格也可正常触发并保留多余材料
--    • 规避原版 MorphShadowChester 调用 SetNumSlots(12) 在本体/RoG 触发 assert 崩溃
-- ============================================================================
if CFG_CHESTER then
    local function ApplyShadowChesterExpanded(inst)
        if inst.components.container and inst.components.container:IsOpen() then
            inst.components.container:Close()
        end
        inst:AddTag("spoiler")
        ApplyContainerPreset(inst, PRESET_4X5)

        local leader = inst.components.follower and inst.components.follower.leader or nil
        if leader ~= nil and leader.MorphShadowEyebone ~= nil then
            leader:MorphShadowEyebone()
        end

        inst.AnimState:SetBuild("chester_shadow_build")
        inst.ChesterState = "SHADOW"
        if inst.MiniMapEntity then
            inst.MiniMapEntity:SetIcon("chestershadow.png")
        end
    end

    local function ApplySnowChesterExpanded(inst)
        inst:AddTag("fridge")
        inst:AddTag("lowcool")
        ApplyContainerPreset(inst, PRESET_4X4)

        local leader = inst.components.follower and inst.components.follower.leader or nil
        if leader ~= nil and leader.MorphSnowEyebone ~= nil then
            leader:MorphSnowEyebone()
        end

        inst.AnimState:SetBuild("chester_snow_build")
        inst.ChesterState = "SNOW"
        if inst.MiniMapEntity then
            inst.MiniMapEntity:SetIcon("chestersnow.png")
        end
    end

    AddPrefabPostInit("chester", function(inst)
        ApplyContainerPreset(inst, PRESET_4X4)

        inst.CanMorph = function(self)
            local world = GetWorld()
            local clock = world and world.components and world.components.clock or nil
            if clock == nil or not clock:IsNight() or clock:GetMoonPhase() ~= "full" or self.ChesterState ~= "NORMAL" then
                return false, false
            end

            local container = self.components and self.components.container or nil
            if container == nil then
                return false, false
            end

            local shadow_slots = 0
            local snow_slots = 0
            local other_for_shadow = false
            local other_for_snow = false

            for i = 1, container:GetNumSlots() do
                local item = container:GetItemInSlot(i)
                if item ~= nil then
                    if item.prefab == "nightmarefuel" then
                        shadow_slots = shadow_slots + 1
                    else
                        other_for_shadow = true
                    end

                    if item.prefab == "bluegem" then
                        snow_slots = snow_slots + 1
                    else
                        other_for_snow = true
                    end
                end
            end

            local can_shadow = (not other_for_shadow) and (shadow_slots >= 9)
            local can_snow = (not other_for_snow) and (snow_slots >= 9)
            return can_shadow, can_snow
        end

        inst.MorphChester = function(self)
            local world = GetWorld()
            local clock = world and world.components and world.components.clock or nil
            if clock == nil or not clock:IsNight() or self.ChesterState ~= "NORMAL" or clock:GetMoonPhase() ~= "full" then
                return
            end

            local container = self.components and self.components.container or nil
            if container == nil then
                return
            end

            local can_shadow, can_snow = self:CanMorph()
            if can_shadow then
                ConsumeOnePerMatchingSlot(container, "nightmarefuel", 9)
                ApplyShadowChesterExpanded(self)
            elseif can_snow then
                ConsumeOnePerMatchingSlot(container, "bluegem", 9)
                ApplySnowChesterExpanded(self)
            end
        end

        local old_onpreload = inst.OnPreLoad
        inst.OnPreLoad = function(self, data)
            if data == nil then
                return
            end
            if data.ChesterState == "SHADOW" then
                ApplyShadowChesterExpanded(self)
                return
            elseif data.ChesterState == "SNOW" then
                ApplySnowChesterExpanded(self)
                return
            end
            if old_onpreload ~= nil then
                old_onpreload(self, data)
            end
        end
    end)
end

-- ============================================================================
-- 6. 海难鹈鹕（packim）：普通/火鹈鹕 4×4，胖鹈鹕 4×5
--    • 胖鹈鹕升级避免原版 SetNumSlots(12) 断言崩溃并正确扩容至 4×5 (20格)
--    • 胖鹈鹕饿瘦/变火鹈鹕时缩容回 4×4 (16格)，自动安全迁移第 17~20 格溢出物品
--    • 火鹈鹕变身保持原版 9 格黑曜石成本（无杂物且至少占 9 格，仅消耗 9 个黑曜石）
-- ============================================================================
if CFG_PACKIM then
    local function BuildFatSounds(base_sounds)
        local fat = {}
        if base_sounds ~= nil then
            for k, v in pairs(base_sounds) do
                fat[k] = v
            end
        end
        fat.close   = "dontstarve_DLC002/creatures/packim/fat_close"
        fat.death   = "dontstarve_DLC002/creatures/packim/fat_death"
        fat.hurt    = "dontstarve_DLC002/creatures/packim/fat_hurt"
        fat.open    = "dontstarve_DLC002/creatures/packim/fat_open"
        fat.swallow = "dontstarve_DLC002/creatures/packim/fat_swallow"
        return fat
    end

    local function WeaponDropped(weapon)
        weapon:Remove()
    end

    AddPrefabPostInit("packim", function(inst)
        local normal_sounds = inst.sounds
        local fat_sounds = BuildFatSounds(normal_sounds)

        ApplyContainerPreset(inst, PRESET_4X4)

        local function ApplyFatPackimExpanded(self)
            ApplyContainerPreset(self, PRESET_4X5)
            self.PackimState = "FAT"
            self.firehunger = 0
            if self.MiniMapEntity then
                self.MiniMapEntity:SetIcon("packim_fat.png")
            end
            self:RemoveTag("fireimmune")
            self.sounds = fat_sounds
        end

        local function ApplyFirePackimExpanded(self)
            ShrinkAndMigrateOverflow(self, PRESET_4X4)
            self.PackimState = "FIRE"
            if self.MiniMapEntity then
                self.MiniMapEntity:SetIcon("packim_fire.png")
            end
            local weapon = SpawnPrefab("firestaff")
            if weapon ~= nil then
                self.components.inventory:Equip(weapon)
                if weapon.components.finiteuses then
                    weapon:RemoveComponent("finiteuses")
                end
                weapon.persists = false
                if weapon.components.inventoryitem then
                    weapon.components.inventoryitem:SetOnDroppedFn(WeaponDropped)
                end
            end
            self:AddTag("fireimmune")
            self.sounds = normal_sounds
        end

        local function ApplyNormalPackimExpanded(self)
            ShrinkAndMigrateOverflow(self, PRESET_4X4)
            self.PackimState = "NORMAL"
            self.firehunger = 0
            if self.components.hunger then
                self.components.hunger.current = 0
            end
            if self.MiniMapEntity then
                self.MiniMapEntity:SetIcon("packim.png")
            end
            self:RemoveTag("fireimmune")
            self.sounds = normal_sounds
        end

        -- 接管黑曜石变火鹈鹕判定（至少 9 格全为黑曜石，无杂物，仅消耗 9 个）
        inst.checkfiretransform = function(self)
            local container = self.components and self.components.container or nil
            if container == nil then
                return false
            end
            local obsidian_slots = 0
            for i = 1, container:GetNumSlots() do
                local item = container:GetItemInSlot(i)
                if item ~= nil then
                    if item.prefab == "obsidian" then
                        obsidian_slots = obsidian_slots + 1
                    else
                        return false
                    end
                end
            end
            if obsidian_slots >= 9 then
                ConsumeOnePerMatchingSlot(container, "obsidian", 9)
                ApplyFirePackimExpanded(self)
                return true
            end
            return false
        end

        -- 接管吃鱼/烤制内容逻辑，确保升级胖鹈鹕走 4×5 扩容分支
        inst.tryeat = function(self)
            local dideat = false
            local container = self.components and self.components.container or nil
            if container == nil then
                return false
            end

            if self.PackimState == "FIRE" then
                for i = 1, container:GetNumSlots() do
                    local item = container:GetItemInSlot(i)
                    if item ~= nil then
                        local replacement = nil
                        if item.components.cookable then
                            replacement = item.components.cookable:GetProduct()
                        elseif item.components.burnable then
                            replacement = "ash"
                        end
                        if replacement ~= nil then
                            local stacksize = 1
                            if item.components.stackable then
                                stacksize = item.components.stackable:StackSize()
                            end
                            local newprefab = SpawnPrefab(replacement)
                            if newprefab ~= nil then
                                if newprefab.components.stackable then
                                    newprefab.components.stackable:SetStackSize(stacksize)
                                end
                                container:RemoveItemBySlot(i)
                                item:Remove()
                                container:GiveItem(newprefab, i)
                            end
                        end
                    end
                end
                return false
            end

            local loot = {}
            for i = 1, container:GetNumSlots() do
                local item = container:GetItemInSlot(i)
                if item ~= nil then
                    if item:HasTag("packimfood") then
                        dideat = true
                        item = container:RemoveItemBySlot(i)
                        if item.components.edible then
                            local cals = item.components.edible:GetHunger()
                            if item.components.stackable then
                                cals = cals * item.components.stackable:StackSize()
                            end
                            self.components.hunger:DoDelta(cals)
                        end
                        item:Remove()
                    elseif item:HasTag("spoiledbypackim") then
                        dideat = true
                        item = container:RemoveItemBySlot(i)
                        if item.components.perishable and item.components.perishable.onperishreplacement then
                            local stack = 1
                            if item.components.stackable then
                                stack = item.components.stackable:StackSize()
                            end
                            for _ = 1, stack do
                                table.insert(loot, item.components.perishable.onperishreplacement)
                            end
                        end
                        if item.components.edible then
                            local cals = item.components.edible:GetHunger()
                            if item.components.stackable then
                                cals = cals * item.components.stackable:StackSize()
                            end
                            self.components.hunger:DoDelta(cals)
                        end
                        item:Remove()
                    end
                end
            end

            if #loot > 0 then
                self.components.lootdropper:SetLoot(loot)
                self:DoTaskInTime(60 * FRAMES, function(ent)
                    if ent:IsValid() and ent.components.lootdropper then
                        ent.components.lootdropper:DropLoot()
                        ent.components.lootdropper:SetLoot({})
                    end
                end)
            end

            if dideat and self.PackimState == "NORMAL" then
                if self.components.hunger:GetCurrent() > TUNING.PACKIM_TRANSFORM_HUNGER then
                    ApplyFatPackimExpanded(self)
                end
            end

            return dideat
        end

        -- 接管胖鹈鹕饿瘦恢复普通形态（安全缩容回 4×4）
        if inst.components.hunger then
            inst.components.hunger:SetOnStarve(function(self)
                if self.PackimState == "FAT" then
                    ApplyNormalPackimExpanded(self)
                    self.sg:GoToState("transform")
                end
            end)
        end

        -- 接管读档还原（规避原版 OnPreLoad 触发断言崩溃或误缩容为 9 格）
        local old_onpreload = inst.OnPreLoad
        inst.OnPreLoad = function(self, data)
            if data == nil then
                return
            end
            if data.PackimState == "FAT" then
                ApplyFatPackimExpanded(self)
                self.AnimState:SetBuild("packim_fat_build")
                self.firehunger = data.firehunger
                return
            elseif data.PackimState == "FIRE" then
                ApplyFirePackimExpanded(self)
                self.AnimState:SetBuild("packim_fire_build")
                self.firehunger = data.firehunger
                return
            end
            if old_onpreload ~= nil then
                old_onpreload(self, data)
            end
        end
    end)
end

-- ============================================================================
-- 7. 哈姆雷特鸟箱（ro_bin）：3×3 → 4×4 (16格)
-- ============================================================================
if CFG_RO_BIN then
    AddPrefabPostInit("ro_bin", function(inst)
        ApplyContainerPreset(inst, PRESET_4X4)
    end)
end
