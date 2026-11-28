name = "箱子与冰箱扩容"
description = "将普通木箱与冰箱默认从 3×3（9格）扩容至 4×4（16格），并为龙鳞箱、海难/哈姆雷特各类箱子、野外与 Boss 宝箱以及切斯特/鹈鹕/鸟箱等跟随宠物箱提供各自独立的「+1行1列」扩容开关。\n\n默认仅开启普通木箱与冰箱（4×4），其余箱子与宠物箱默认保持原版，可在配置中按需随时开启：\n• 普通木箱 / 冰箱 / 水上木箱 / 鸟箱：3×3 → 4×4（16格）\n• 龙鳞箱 / 树根箱：3×4 → 4×5（20格，树根箱主副容器自动同步）\n• 软木桶：1×4 → 2×5（10格）\n• 切斯特：4×4（16格），满月 9 格蓝宝石升级冰切（保持 4×4），9 格梦魇燃料升级暗影切斯特（4×5，20格）\n• 海难鹈鹕：4×4（16格），胖鹈鹕同步扩容至 4×5（20格），火鹈鹕 9 格黑曜石升级且变回普通时安全迁移溢出物品\n\n原生复用并等比缩放原版开合动画，兼容本体 / 巨人国 / 海难 / 哈姆雷特，完美兼容「背包右键整理」与「附近取材制作」。"
author = "fuliez"
version = "1.0.0"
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
            { description = "4×4 (16格)", data = true },
            { description = "原版 3×3 (9格)", data = false },
        },
        default = true,
    },
    {
        name = "icebox",
        label = "冰箱",
        options =
        {
            { description = "4×4 (16格)", data = true },
            { description = "原版 3×3 (9格)", data = false },
        },
        default = true,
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
