--瞭望塔
local BuildWatchBtn = class("BuildWatchBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function BuildWatchBtn:create(param)
    local btn = BuildWatchBtn.new(param)
    btn:initBtn()    
    return btn
end

function BuildWatchBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()

    self:addBtn({
        icon = "icon_junshixiangqing.png",
        text = "102278",    --102278=军情
        callback = function ()
            self:hideSelf()
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("WatchtowerView"), "name")
            LuaController:call("openPopViewInLua", dict)
        end
    })

    self:addExtensionBtn()
end

return BuildWatchBtn