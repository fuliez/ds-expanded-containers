name = "箱子与冰箱扩容"
description = "提供全 DLC 储物箱、冰箱、跟随宠物箱与各类背包的灵活扩容方案：\n\n• 全部箱子与宠物箱均支持「原版 / 一档 / 二档」三档自由切换：\n  - 普通木箱 / 冰箱（默认一档）：原版 3×3 → 4×4 (16格) / 5×5 (25格)\n  - 龙鳞箱 / 树根箱（默认原版）：原版 3×4 → 4×5 (20格) / 6×5 (30格)\n  - 水上木箱 / 鸟箱（默认原版）：原版 3×3 → 4×4 (16格) / 5×5 (25格)\n  - 软木桶（默认原版）：原版 1×4 → 2×5 (10格) / 3×6 (18格)\n  - 野外与Boss宝箱、切斯特、海难鹈鹕（默认原版）：同步支持一档 (4×4/4×5) 与二档 (5×5/6×5)，切斯特与火鹈鹕均保持原版 9 格升级成本\n• 各类背包扩容（默认开启）：全 DLC 背包与旋涡斗篷统一 +4 格（支持不含斗篷或关闭），防遮挡智能布局；另提供保鲜类背包（保鲜背包/海上麻袋/厨师包）独立扩展至同扩容坎普斯 3×6 (18格) 选项\n\n完美兼容「独立背包装备槽」「整合背包模式」「背包右键整理」与「附近取材制作」，任意箱包降容均自动有序迁移防丢物。"
author = "fuliez"
version = "1.3.0"
forumthread = ""

-- 饥荒单机版（含 WeGame / Steam 全 DLC）固定为 API Version 6
api_version = 6

dont_starve_compatible = true
reign_of_giants_compatible = true
shipwrecked_compatible = true
hamlet_compatible = true

icon_atlas = "modicon.xml"
icon = "modicon.tex"

configuration_options =
{
    {
        name = "treasurechest",
        label = "普通木箱",
        options =
        {
            { description = "原版 3×3 (9格)", data = false },
            { description = "4×4 (16格)", data = true },
            { description = "5×5 (25格)", data = "5x5" },
        },
        default = true,
    },
    {
        name = "icebox",
        label = "冰箱",
        options =
        {
            { description = "原版 3×3 (9格)", data = false },
            { description = "4×4 (16格)", data = true },
            { description = "5×5 (25格)", data = "5x5" },
        },
        default = true,
    },
    {
        name = "backpacks",
        label = "各类背包扩容",
        options =
        {
            { description = "全部+4格(含旋涡斗篷)", data = "all" },
            { description = "纯背包+4格(不含斗篷)", data = "pure_only" },
            { description = "原版格数(关闭)", data = false },
        },
        default = "all",
    },
    {
        name = "insulated_backpacks",
        label = "保鲜类背包容量",
        options =
        {
            { description = "跟随通用设定", data = false },
            { description = "同坎普斯 3×6 (18格)", data = "krampus_18" },
        },
        default = false,
    },
    {
        name = "dragonflychest",
        label = "龙鳞箱",
        options =
        {
            { description = "原版 3×4 (12格)", data = false },
            { description = "4×5 (20格)", data = true },
            { description = "6×5 (30格)", data = "tier2" },
        },
        default = false,
    },
    {
        name = "waterchest",
        label = "水上木箱(海难)",
        options =
        {
            { description = "原版 3×3 (9格)", data = false },
            { description = "4×4 (16格)", data = true },
            { description = "5×5 (25格)", data = "tier2" },
        },
        default = false,
    },
    {
        name = "corkchest",
        label = "软木桶(哈姆雷特)",
        options =
        {
            { description = "原版 1×4 (4格)", data = false },
            { description = "2×5 (10格)", data = true },
            { description = "3×6 (18格)", data = "tier2" },
        },
        default = false,
    },
    {
        name = "roottrunk",
        label = "树根箱(哈姆雷特)",
        options =
        {
            { description = "原版 3×4 (12格)", data = false },
            { description = "4×5 (20格)", data = true },
            { description = "6×5 (30格)", data = "tier2" },
        },
        default = false,
    },
    {
        name = "wild_chests",
        label = "野外与Boss宝箱",
        options =
        {
            { description = "原版大小", data = false },
            { description = "一档 4×4/4×5", data = true },
            { description = "二档 5×5/6×5", data = "tier2" },
        },
        default = false,
    },
    {
        name = "chester",
        label = "切斯特(含影/冰切)",
        options =
        {
            { description = "原版 3×3/3×4", data = false },
            { description = "4×4 / 影切4×5", data = true },
            { description = "5×5 / 影切6×5", data = "tier2" },
        },
        default = false,
    },
    {
        name = "packim",
        label = "鹈鹕(海难宠物)",
        options =
        {
            { description = "原版 3×3/3×4", data = false },
            { description = "4×4 / 胖鹈鹕4×5", data = true },
            { description = "5×5 / 胖鹈鹕6×5", data = "tier2" },
        },
        default = false,
    },
    {
        name = "ro_bin",
        label = "鸟箱(哈姆雷特)",
        options =
        {
            { description = "原版 3×3 (9格)", data = false },
            { description = "4×4 (16格)", data = true },
            { description = "5×5 (25格)", data = "tier2" },
        },
        default = false,
    },
}
