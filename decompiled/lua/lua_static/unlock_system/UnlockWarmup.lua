--[[ 随 guiCommon preload_lua 提前加载解锁相关模块，避免首次点开建筑环菜单时冷加载卡顿。
    仅 require + 读一次功能开关，不预拉建筑散表（各 buildType 仍按需首次解析并缓存）。
]]
pcall(function()
    require("unlock_system.UnlockTrace")
    local UnlockController = require("unlock_system.UnlockController")
    if UnlockController and type(UnlockController.isUnlockConditionEnabled) == "function" then
        UnlockController.isUnlockConditionEnabled()
    end
    require("unlock_system.BuildingUnlockScatter")
end)

return {}
