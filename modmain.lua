local Vector3 = GLOBAL.Vector3
local GetWorld = GLOBAL.GetWorld
local GetPlayer = GLOBAL.GetPlayer
local SpawnPrefab = GLOBAL.SpawnPrefab
local TUNING = GLOBAL.TUNING
local FRAMES = GLOBAL.FRAMES

-- 读取容器扩容档位配置（0 = 原版, 1 = 一档扩容, 2 = 二档扩容；完全兼容旧版 false / true / "5x5"）
local function GetTierConfig(name, default_tier)
    local val = GetModConfigData(name)
    if val == nil then
        return default_tier
    end
    if val == "tier2" or val == "5x5" or val == "6x5" or val == "3x6"
        or val == 2 or val == 25 or val == 30 or val == 18
    then
        return 2
    elseif val == true or val == "tier1" or val == "4x4" or val == "4x5" or val == "2x5"
        or val == 1 or val == 16 or val == 20 or val == 10
    then
        return 1
    end
    return 0
end

-- 读取背包扩容配置（"all" = 含旋涡斗篷, "pure_only" = 仅纯背包, false = 关闭）
local function GetBackpackModeConfig(name, default_mode)
    local val = GetModConfigData(name)
    if val == nil then
        return default_mode
    end
    if val == "all" or val == true then
        return "all"
    elseif val == "pure_only" then
        return "pure_only"
    end
    return false
end

-- 读取保鲜类背包独立扩容配置（"krampus_18" = 同扩容坎普斯 3×6 18格, false = 跟随通用背包设定）
local function GetInsulatedBackpackModeConfig(name, default_mode)
    local val = GetModConfigData(name)
    if val == nil then
        return default_mode
    end
    if val == "krampus_18" or val == true or val == 18 or val == "3x6" then
        return "krampus_18"
    end
    return false
end

local CFG_TREASURECHEST       = GetTierConfig("treasurechest", 1)
local CFG_ICEBOX              = GetTierConfig("icebox", 1)
local CFG_BACKPACKS           = GetBackpackModeConfig("backpacks", "all")
local CFG_INSULATED_BACKPACKS = GetInsulatedBackpackModeConfig("insulated_backpacks", false)
local CFG_DRAGONFLYCHEST      = GetTierConfig("dragonflychest", 0)
local CFG_WATERCHEST          = GetTierConfig("waterchest", 0)
local CFG_CORKCHEST           = GetTierConfig("corkchest", 0)
local CFG_ROOTTRUNK           = GetTierConfig("roottrunk", 0)
local CFG_WILD_CHESTS         = GetTierConfig("wild_chests", 0)
local CFG_CHESTER             = GetTierConfig("chester", 0)
local CFG_PACKIM              = GetTierConfig("packim", 0)
local CFG_RO_BIN              = GetTierConfig("ro_bin", 0)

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

local function BuildSideGridSlotPos(cols, rows, step_x, step_y, center_x, center_y)
    local slots = {}
    local half_x = (cols - 1) * 0.5
    local half_y = (rows - 1) * 0.5
    for row = 0, rows - 1 do
        local y = center_y + (half_y - row) * step_y
        for col = 0, cols - 1 do
            local x = center_x + (col - half_x) * step_x
            table.insert(slots, Vector3(x, y, 0))
        end
    end
    return slots
end

local function BuildPack7SlotPos()
    local slots = {}
    for row = 0, 2 do
        local y = 114 - row * 75
        table.insert(slots, Vector3(-162, y, 0))
        table.insert(slots, Vector3(-87, y, 0))
    end
    table.insert(slots, Vector3(-124.5, -111, 0))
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

-- 原版 3×3 (9格) → 5×5 (25格)
local PRESET_5X5 = {
    slotpos = BuildGridSlotPos(5, 5, 75),
    animbank = "ui_chest_3x3",
    animbuild = "ui_chest_3x3",
    widgetpos = Vector3(0, 245, 0),
    widgetpos_controller = Vector3(0, 245, 0),
    side_align_tip = 235,
    bg_scale_x = 1.62,
    bg_scale_y = 1.62,
}

-- 原版 3×4 (12格) 一档 → 4×5 (20格)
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

-- 原版 3×4 (12格) 二档 → 6×5 (30格，横向 6列×5行，100% 原大且与 5×5 等高不压人物)
local PRESET_6X5 = {
    slotpos = BuildGridSlotPos(6, 5, 75),
    animbank = "ui_chest_3x3",
    animbuild = "ui_chest_3x3",
    widgetpos = Vector3(0, 245, 0),
    widgetpos_controller = Vector3(0, 245, 0),
    side_align_tip = 275,
    bg_scale_x = 1.95,
    bg_scale_y = 1.62,
}

-- 原版 1×4 (4格，软木桶) 一档 → 2×5 (10格)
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

-- 原版 1×4 (4格，软木桶) 二档 → 3×6 (18格，+2行2列，0.90x 微缩使占屏高度同 5×5)
local PRESET_3X6 = {
    slotpos = BuildGridSlotPos(3, 6, 75),
    animbank = "ui_chester_shadow_3x4",
    animbuild = "ui_chester_shadow_3x4",
    widgetpos = Vector3(0, 245, 0),
    widgetpos_controller = Vector3(0, 245, 0),
    side_align_tip = 160,
    bg_scale_x = 1.00,
    bg_scale_y = 1.51,
    widget_scale_mult = 0.90,
}

-- 按配置档位选择对应预设（0 = nil 原版, 1 = 一档, 2 = 二档）
local function SelectTierPreset(tier, preset_tier1, preset_tier2)
    if tier == 2 then
        return preset_tier2
    elseif tier == 1 then
        return preset_tier1
    end
    return nil
end

-- 背包预设 A：3格 → 7格（哈姆雷特隐藏邮差包 mailpack）
local PRESET_PACK_7 = {
    slotpos = BuildPack7SlotPos(),
    animbank = "ui_backpack_2x4",
    animbuild = "ui_backpack_2x4",
    widgetpos = Vector3(-5, -70, 0),
}

-- 背包预设 B：4格 (1×4) → 8格 (2×4，草编包 thatchpack，原生复用普通背包动画)
local PRESET_PACK_2X4 = {
    slotpos = BuildSideGridSlotPos(2, 4, 75, 75, -124.5, 1.5),
    animbank = "ui_backpack_2x4",
    animbuild = "ui_backpack_2x4",
    widgetpos = Vector3(-5, -70, 0),
}

-- 背包预设 C：8格 (2×4) → 12格 (2×6，普通背包/保鲜包/海上麻袋/海盗包/厨师包，原生复用猪皮包动画)
local PRESET_PACK_2X6 = {
    slotpos = BuildSideGridSlotPos(2, 6, 75, 75, -124.5, -17.5),
    animbank = "ui_piggyback_2x6",
    animbuild = "ui_piggyback_2x6",
    widgetpos = Vector3(-5, -90, 0),
}

-- 背包预设 D：10格 (2×5) → 14格 (2×7，哈姆雷特旋涡斗篷 armorvortexcloak，原生复用小偷包动画)
local PRESET_PACK_2X7 = {
    slotpos = BuildSideGridSlotPos(2, 7, 75, 75, -124.5, 15.0),
    animbank = "ui_krampusbag_2x8",
    animbuild = "ui_krampusbag_2x8",
    widgetpos = Vector3(-5, -110, 0),
}

-- 背包预设 E：12格 (2×6) → 16格 (2×8，猪皮包 piggyback，整体 0.86x 微缩避让右上状态栏与右下地图按钮)
local PRESET_PACK_2X8 = {
    slotpos = BuildSideGridSlotPos(2, 8, 75, 75, -124.5, -18.0),
    animbank = "ui_piggyback_2x6",
    animbuild = "ui_piggyback_2x6",
    widgetpos = Vector3(-14, -96, 0),
    bg_scale_x = 1.00,
    bg_scale_y = 1.28,
    bg_pos_x = 0,
    bg_pos_y = 5.0,
    widget_scale_mult = 0.86,
}

-- 背包预设 F：18格 (3×6，坎普斯背包 krampus_sack 及开启 18 格选项时的保鲜类背包，3列矩形保持 100% 原尺寸且上下零遮挡)
local PRESET_PACK_3X6 = {
    slotpos = BuildSideGridSlotPos(3, 6, 75, 75, -162.0, 15.0),
    animbank = "ui_krampusbag_2x8",
    animbuild = "ui_krampusbag_2x8",
    widgetpos = Vector3(-5, -100, 0),
    bg_scale_x = 1.38,
    bg_scale_y = 0.88,
    bg_pos_x = 9.8,
    bg_pos_y = 1.8,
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
    if inst == nil or preset == nil or inst.components == nil or inst.components.container == nil then
        return
    end
    local container = inst.components.container
    SafeSetNumSlots(container, #preset.slotpos)
    container.widgetslotpos = preset.slotpos
    container.widgetanimbank = preset.animbank
    container.widgetanimbuild = preset.animbuild
    container.widgetpos = preset.widgetpos
    if preset.widgetpos_controller ~= nil then
        container.widgetpos_controller = preset.widgetpos_controller
    end
    if preset.side_align_tip ~= nil then
        container.side_align_tip = preset.side_align_tip
    end
    if preset.bg_scale_x ~= nil and preset.bg_scale_y ~= nil then
        container._ec_bg_scale = { preset.bg_scale_x, preset.bg_scale_y }
    else
        container._ec_bg_scale = nil
    end
    if preset.bg_pos_x ~= nil and preset.bg_pos_y ~= nil then
        container._ec_bg_pos = { preset.bg_pos_x, preset.bg_pos_y }
    else
        container._ec_bg_pos = nil
    end
    container._ec_widget_scale_mult = preset.widget_scale_mult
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
-- 2. UI 容器与整合背包适配（全 DLC 通用）
--    • ContainerWidget:Open：复用原版 bganim 缩放/偏移并支持 2×8 猪皮包整体防遮挡微缩，
--      完美兼容「背包右键整理」空白区右键判定与手柄缩放
--    • InventoryBar:Rebuild：整合背包模式下若背包格数超出主物品栏（16/18格或薇勒12格栏），
--      跨本体/RoG/SW/Hamlet 统一对齐下排槽位并按需扩展底板宽度
--    • Container:OnLoad：任意箱子/树根箱/背包降容或关闭扩容后读档时，按槽位序优先保留前排物品、
--      尝试堆叠或迁入剩余空位，仍放不下的溢出物品安全转入玩家物品栏或掉落在容器/玩家脚下
--      （防止装备态背包与隐藏在 (0, 0, 0) 的哈姆雷特共享主树根箱 roottrunk 误将溢出物掉在世界原点）
-- ============================================================================
local BASE_CONTAINER_WIDGET_SCALE = 0.6
local INV_W = 68
local INV_SEP = 12
local INV_INTERSEP = 28

AddClassPostConstruct("widgets/containerwidget", function(self)
    local old_scaleto = self.ScaleTo
    if type(old_scaleto) == "function" then
        self.ScaleTo = function(cw, from, to, time, fn)
            local mult = cw._ec_widget_scale_mult
            if mult ~= nil and type(from) == "number" and type(to) == "number" then
                return old_scaleto(cw, from * mult, to * mult, time, fn)
            end
            return old_scaleto(cw, from, to, time, fn)
        end
    end

    local old_open = self.Open
    self.Open = function(cw, container, doer, boatwidget)
        old_open(cw, container, doer, boatwidget)
        local cont = (not boatwidget) and container and container.components and container.components.container or nil

        local wmult = cont and cont._ec_widget_scale_mult or nil
        if wmult ~= nil then
            cw._ec_widget_scale_mult = wmult
            local s = BASE_CONTAINER_WIDGET_SCALE * wmult
            cw:SetScale(s, s, s)
        elseif cw._ec_widget_scale_mult ~= nil then
            cw._ec_widget_scale_mult = nil
            cw:SetScale(BASE_CONTAINER_WIDGET_SCALE, BASE_CONTAINER_WIDGET_SCALE, BASE_CONTAINER_WIDGET_SCALE)
        end

        if cw.bganim ~= nil then
            local scale = cont and cont._ec_bg_scale or nil
            if scale ~= nil then
                cw.bganim:SetScale(scale[1], scale[2], 1)
            else
                local hscale = (cw.widgetinfo and cw.widgetinfo.hscale) or 1
                cw.bganim:SetScale(hscale, 1, 1)
            end

            local bg_pos = cont and cont._ec_bg_pos or nil
            if bg_pos ~= nil then
                cw.bganim:SetPosition(bg_pos[1], bg_pos[2], 0)
            else
                cw.bganim:SetPosition(0, 0, 0)
            end
        end
    end
end)

AddClassPostConstruct("widgets/inventorybar", function(self)
    local old_rebuild = self.Rebuild
    self.Rebuild = function(inv, ...)
        local ret = old_rebuild(inv, ...)
        if inv.backpack ~= nil and inv.backpackinv ~= nil and inv.inv ~= nil then
            local num_bp = #inv.backpackinv
            local num_inv = #inv.inv
            if num_bp > num_inv and num_inv > 0 then
                local last_x = 0
                for k = 1, num_bp do
                    local slot = inv.backpackinv[k]
                    if slot ~= nil then
                        local x
                        if k <= num_inv and inv.inv[k] ~= nil then
                            x = inv.inv[k]:GetPosition().x
                        elseif k == num_inv + 1 then
                            x = last_x + INV_W + INV_INTERSEP
                        else
                            x = last_x + INV_W + INV_SEP
                        end
                        slot:SetPosition(x, 0, 0)
                        last_x = x
                    end
                end

                local first_slot = inv.backpackinv[1]
                local last_slot = inv.backpackinv[num_bp]
                if first_slot ~= nil and last_slot ~= nil then
                    local first_x = first_slot:GetPosition().x
                    local final_x = last_slot:GetPosition().x
                    local bottom_span = (final_x - first_x) + INV_W
                    local num_equip = inv.equipslotinfo and #inv.equipslotinfo or 3
                    local num_intersep = math.floor(num_inv / 5) + 1
                    local top_span = (num_inv + num_equip) * INV_W
                        + (num_inv + num_equip - 2 - num_intersep) * INV_SEP
                        + INV_INTERSEP * num_intersep

                    if bottom_span > top_span then
                        local center_shift = (first_x + final_x) * 0.5
                        for k = 1, num_bp do
                            local s = inv.backpackinv[k]
                            if s ~= nil then
                                local pos = s:GetPosition()
                                s:SetPosition(pos.x - center_shift, pos.y, pos.z)
                            end
                        end
                        local needed_scale = (1.15 * bottom_span) / 1480
                        if inv.bg ~= nil and needed_scale > inv.bg:GetScale().x then
                            inv.bg:SetScale(needed_scale, 1, 1)
                        end
                        if inv.bgcover ~= nil and needed_scale > inv.bgcover:GetScale().x then
                            inv.bgcover:SetScale(needed_scale, 1, 1)
                        end
                    end
                end
            end
        end
        return ret
    end
end)

local container_onload_hooked = false
AddComponentPostInit("container", function(self)
    if container_onload_hooked then
        return
    end
    local mt = GLOBAL.getmetatable(self)
    local cls = (type(mt) == "table" and mt.__index) or mt
    if type(cls) ~= "table" or type(cls.OnLoad) ~= "function" then
        return
    end
    container_onload_hooked = true

    local old_onload = cls.OnLoad
    cls.OnLoad = function(cont, data, newents)
        local spawn_save_record = GLOBAL.SpawnSaveRecord
        if cont.inst ~= nil
            and data ~= nil
            and type(data.items) == "table"
            and type(spawn_save_record) == "function"
        then
            local max_slots = cont.numslots or 0
            local has_overflow_slot = false
            local sorted_keys = {}
            for k, _ in pairs(data.items) do
                if type(k) == "number" then
                    table.insert(sorted_keys, k)
                    if k > max_slots then
                        has_overflow_slot = true
                    end
                end
            end

            if has_overflow_slot then
                table.sort(sorted_keys)
                local pending_drop = {}
                for _, k in ipairs(sorted_keys) do
                    local v = data.items[k]
                    if v ~= nil then
                        local item = spawn_save_record(v, newents)
                        if item ~= nil then
                            local target_slot = (k <= max_slots) and k or nil
                            local ok = cont:GiveItem(item, target_slot, nil, false, true)
                            if not ok and item:IsValid() then
                                table.insert(pending_drop, item)
                            end
                        end
                    end
                end

                if type(data.boatequipitems) == "table" and type(cont.Equip) == "function" then
                    for _, v in pairs(data.boatequipitems) do
                        local equip_item = spawn_save_record(v, newents)
                        if equip_item ~= nil then
                            cont:Equip(equip_item, false)
                        end
                    end
                end

                if #pending_drop > 0 then
                    cont.inst:DoTaskInTime(0, function(ent)
                        local is_inv_item = ent:IsValid()
                            and ent.components ~= nil
                            and ent.components.inventoryitem ~= nil
                        local is_hidden_roottrunk = ent:IsValid() and ent.prefab == "roottrunk"

                        local target_inv = nil
                        local anchor = nil
                        if is_inv_item then
                            local grand_owner = ent.components.inventoryitem:GetGrandOwner()
                            if grand_owner ~= nil and grand_owner:IsValid() then
                                target_inv = grand_owner.components and grand_owner.components.inventory or nil
                                anchor = grand_owner
                            else
                                anchor = ent
                            end
                        elseif is_hidden_roottrunk then
                            local player = GetPlayer ~= nil and GetPlayer() or nil
                            if player ~= nil and player:IsValid() then
                                target_inv = player.components and player.components.inventory or nil
                                anchor = player
                            else
                                anchor = ent
                            end
                        elseif ent:IsValid() then
                            anchor = ent
                        end

                        for i = 1, #pending_drop do
                            local overflow_item = pending_drop[i]
                            if overflow_item ~= nil and overflow_item:IsValid() then
                                if target_inv ~= nil then
                                    target_inv:GiveItem(overflow_item)
                                elseif anchor ~= nil and anchor.Transform ~= nil then
                                    overflow_item.Transform:SetPosition(anchor.Transform:GetWorldPosition())
                                    if overflow_item.components ~= nil and overflow_item.components.inventoryitem ~= nil then
                                        overflow_item.components.inventoryitem:OnDropped(true)
                                    end
                                end
                            end
                        end
                    end)
                end
                return
            end
        end
        return old_onload(cont, data, newents)
    end
end)

-- ============================================================================
-- 3. 常规箱子与冰箱（全部支持 原版 / 一档 / 二档 三档自由切换）
-- ============================================================================
local PRESET_TREASURECHEST = SelectTierPreset(CFG_TREASURECHEST, PRESET_4X4, PRESET_5X5)
if PRESET_TREASURECHEST ~= nil then
    AddPrefabPostInit("treasurechest", function(inst)
        ApplyContainerPreset(inst, PRESET_TREASURECHEST)
    end)
end

local PRESET_ICEBOX = SelectTierPreset(CFG_ICEBOX, PRESET_4X4, PRESET_5X5)
if PRESET_ICEBOX ~= nil then
    AddPrefabPostInit("icebox", function(inst)
        ApplyContainerPreset(inst, PRESET_ICEBOX)
    end)
end

local PRESET_DRAGONFLYCHEST = SelectTierPreset(CFG_DRAGONFLYCHEST, PRESET_4X5, PRESET_6X5)
if PRESET_DRAGONFLYCHEST ~= nil then
    AddPrefabPostInit("dragonflychest", function(inst)
        ApplyContainerPreset(inst, PRESET_DRAGONFLYCHEST)
    end)
end

local PRESET_WATERCHEST = SelectTierPreset(CFG_WATERCHEST, PRESET_4X4, PRESET_5X5)
if PRESET_WATERCHEST ~= nil then
    AddPrefabPostInit("waterchest", function(inst)
        ApplyContainerPreset(inst, PRESET_WATERCHEST)
    end)
end

local PRESET_CORKCHEST = SelectTierPreset(CFG_CORKCHEST, PRESET_2X5, PRESET_3X6)
if PRESET_CORKCHEST ~= nil then
    AddPrefabPostInit("corkchest", function(inst)
        ApplyContainerPreset(inst, PRESET_CORKCHEST)
    end)
end

-- 哈姆雷特共享树根箱：必须同时扩容隐藏主容器 roottrunk 与实体子箱 roottrunk_child
local PRESET_ROOTTRUNK = SelectTierPreset(CFG_ROOTTRUNK, PRESET_4X5, PRESET_6X5)
if PRESET_ROOTTRUNK ~= nil then
    AddPrefabPostInit("roottrunk", function(inst)
        ApplyContainerPreset(inst, PRESET_ROOTTRUNK)
    end)
    AddPrefabPostInit("roottrunk_child", function(inst)
        ApplyContainerPreset(inst, PRESET_ROOTTRUNK)
    end)
end

-- ============================================================================
-- 4. 野外与 Boss 宝箱合集（排除取空即沉的海难章鱼王宝箱 octopuschest）
--    • 一档：9格箱 → 4×4 (16格)，犀牛箱 → 4×5 (20格)
--    • 二档：9格箱 → 5×5 (25格)，犀牛箱 → 6×5 (30格)
-- ============================================================================
if CFG_WILD_CHESTS > 0 then
    local wild_base_preset = SelectTierPreset(CFG_WILD_CHESTS, PRESET_4X4, PRESET_5X5)
    local wild_large_preset = SelectTierPreset(CFG_WILD_CHESTS, PRESET_4X5, PRESET_6X5)

    local wild_9slot_chests = { "pandoraschest", "skullchest", "luggagechest", "krakenchest" }
    for _, prefab in ipairs(wild_9slot_chests) do
        AddPrefabPostInit(prefab, function(inst)
            ApplyContainerPreset(inst, wild_base_preset)
        end)
    end

    AddPrefabPostInit("minotaurchest", function(inst)
        ApplyContainerPreset(inst, wild_large_preset)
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
        ApplyContainerPreset(inst, wild_base_preset)
        inst:ListenForEvent("itemget", function() RefreshAntChestBuildAllSlots(inst) end)
        inst:ListenForEvent("itemlose", function() RefreshAntChestBuildAllSlots(inst) end)
        inst:DoTaskInTime(0.05, RefreshAntChestBuildAllSlots)
    end)
end

-- ============================================================================
-- 5. 切斯特（chester）：一档 普通/冰切 4×4 + 影切 4×5；二档 普通/冰切 5×5 + 影切 6×5
--    • 保持原版 9 格升级成本（满月夜晚，箱内全为蓝宝石或梦魇燃料且占满至少 9 格，无杂物）
--    • 升级仅消耗 9 个对应材料（每格扣 1 个），放满 16/25 格也可正常触发并保留多余材料
--    • 规避原版 MorphShadowChester 调用 SetNumSlots(12) 在本体/RoG 触发 assert 崩溃
-- ============================================================================
if CFG_CHESTER > 0 then
    local chester_base_preset = SelectTierPreset(CFG_CHESTER, PRESET_4X4, PRESET_5X5)
    local chester_shadow_preset = SelectTierPreset(CFG_CHESTER, PRESET_4X5, PRESET_6X5)

    local function ApplyShadowChesterExpanded(inst)
        if inst.components.container and inst.components.container:IsOpen() then
            inst.components.container:Close()
        end
        inst:AddTag("spoiler")
        ApplyContainerPreset(inst, chester_shadow_preset)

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
        ApplyContainerPreset(inst, chester_base_preset)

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
        ApplyContainerPreset(inst, chester_base_preset)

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
-- 6. 海难鹈鹕（packim）：一档 普通/火鹈鹕 4×4 + 胖鹈鹕 4×5；二档 普通/火鹈鹕 5×5 + 胖鹈鹕 6×5
--    • 胖鹈鹕升级避免原版 SetNumSlots(12) 断言崩溃并正确扩容至 4×5 (20格) / 6×5 (30格)
--    • 胖鹈鹕饿瘦/变火鹈鹕时缩容回 4×4 (16格) / 5×5 (25格)，自动安全迁移溢出格子物品
--    • 火鹈鹕变身保持原版 9 格黑曜石成本（无杂物且至少占 9 格，仅消耗 9 个黑曜石）
-- ============================================================================
if CFG_PACKIM > 0 then
    local packim_base_preset = SelectTierPreset(CFG_PACKIM, PRESET_4X4, PRESET_5X5)
    local packim_fat_preset = SelectTierPreset(CFG_PACKIM, PRESET_4X5, PRESET_6X5)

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

        ApplyContainerPreset(inst, packim_base_preset)

        local function ApplyFatPackimExpanded(self)
            ApplyContainerPreset(self, packim_fat_preset)
            self.PackimState = "FAT"
            self.firehunger = 0
            if self.MiniMapEntity then
                self.MiniMapEntity:SetIcon("packim_fat.png")
            end
            self:RemoveTag("fireimmune")
            self.sounds = fat_sounds
        end

        local function ApplyFirePackimExpanded(self)
            ShrinkAndMigrateOverflow(self, packim_base_preset)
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
            ShrinkAndMigrateOverflow(self, packim_base_preset)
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

        -- 接管吃鱼/烤制内容逻辑，确保升级胖鹈鹕走 4×5 / 6×5 扩容分支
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

        -- 接管胖鹈鹕饿瘦恢复普通形态（安全缩容回 4×4 / 5×5）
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
-- 7. 哈姆雷特鸟箱（ro_bin）：一档 4×4 (16格)，二档 5×5 (25格)
-- ============================================================================
local PRESET_RO_BIN = SelectTierPreset(CFG_RO_BIN, PRESET_4X4, PRESET_5X5)
if PRESET_RO_BIN ~= nil then
    AddPrefabPostInit("ro_bin", function(inst)
        ApplyContainerPreset(inst, PRESET_RO_BIN)
    end)
end

-- ============================================================================
-- 8. 全 DLC 背包扩容（统一 +4 格，智能防遮挡布局；保鲜类背包另可独立扩至 3×6 18格）
--    • 草编包 thatchpack：4 → 8格 (2×4)
--    • 隐藏邮差包 mailpack：3 → 7格
--    • 普通背包 backpack / 海盗包 piratepack：8 → 12格 (2×6)
--    • 保鲜类背包（保鲜包 icepack / 海上麻袋 seasack / 厨师包 spicepack）：
--      默认跟随通用设定（原版 8格 / 通用+4 为 12格 2×6），
--      开启 insulated_backpacks = "krampus_18" 后独立扩至 18格 (3×6，与扩容坎普斯一致)
--    • 哈姆雷特旋涡斗篷 armorvortexcloak（仅 "all" 档）：10 → 14格 (2×7)
--    • 猪皮包 piggyback：12 → 16格 (2×8，整体 0.86x 微缩避开右上状态栏与右下地图按钮)
--    • 坎普斯背包 krampus_sack：14 → 18格 (3×6 矩形保持 100% 原大图标，上下零遮挡)
-- ============================================================================
if CFG_BACKPACKS ~= false then
    AddPrefabPostInit("thatchpack", function(inst)
        ApplyContainerPreset(inst, PRESET_PACK_2X4)
    end)

    AddPrefabPostInit("mailpack", function(inst)
        ApplyContainerPreset(inst, PRESET_PACK_7)
    end)

    local standard_packs_8_to_12 = {
        "backpack",
        "piratepack",
    }
    for _, prefab in ipairs(standard_packs_8_to_12) do
        AddPrefabPostInit(prefab, function(inst)
            ApplyContainerPreset(inst, PRESET_PACK_2X6)
        end)
    end

    AddPrefabPostInit("piggyback", function(inst)
        ApplyContainerPreset(inst, PRESET_PACK_2X8)
    end)

    AddPrefabPostInit("krampus_sack", function(inst)
        ApplyContainerPreset(inst, PRESET_PACK_3X6)
    end)

    if CFG_BACKPACKS == "all" then
        AddPrefabPostInit("armorvortexcloak", function(inst)
            ApplyContainerPreset(inst, PRESET_PACK_2X7)
        end)
    end
end

local insulated_pack_preset = nil
if CFG_INSULATED_BACKPACKS == "krampus_18" then
    insulated_pack_preset = PRESET_PACK_3X6
elseif CFG_BACKPACKS ~= false then
    insulated_pack_preset = PRESET_PACK_2X6
end

if insulated_pack_preset ~= nil then
    local insulated_packs = {
        "icepack",
        "seasack",
        "spicepack",
    }
    for _, prefab in ipairs(insulated_packs) do
        AddPrefabPostInit(prefab, function(inst)
            ApplyContainerPreset(inst, insulated_pack_preset)
        end)
    end
end
