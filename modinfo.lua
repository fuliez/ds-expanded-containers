name = "箱子与冰箱扩容"
description = "提供全 DLC 储物箱、冰箱、各类背包以及跟随宠物箱的温和扩容方案：\n\n• 普通木箱 / 冰箱：默认扩容至 4×4（16格），可选 5×5（25格）或切回原版 3×3（9格）\n• 各类背包扩容（默认开启）：全 DLC 背包统一增加 4 格——草编包 4→8格（2×4），普通背包/保鲜包/海上麻袋/海盗包/厨师包 8→12格（2×6），旋涡斗篷 10→14格（2×7），猪皮包 12→16格（2×8 防遮挡微缩），坎普斯背包 14→18格（3×6 矩形保原尺寸），可设为不含旋涡斗篷或关闭\n• 其他可选箱子与宠物箱（默认原版，按需开启）：龙鳞箱/树根箱 4×5、水上木箱/鸟箱 4×4、软木桶 2×5、野外与Boss宝箱、切斯特与海难鹈鹕（保持原版 9 格材料升级机制）\n\n完美兼容「独立背包装备槽」「整合背包模式」「背包右键整理」与「附近取材制作」，缩容自动迁移防丢物。"
author = "fuliez"
version = "1.1.0"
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
        name = "dragonflychest",
        label = "龙鳞箱",
        options =
        {
            { description = "原版 3×4 (12格)", data = false },
            { description = "4×5 (20格)", data = true },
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
        },
        default = false,
    },
    {
        name = "wild_chests",
        label = "野外与Boss宝箱",
        options =
        {
            { description = "原版大小", data = false },
            { description = "+1行1列", data = true },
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
        },
        default = false,
    },
}
