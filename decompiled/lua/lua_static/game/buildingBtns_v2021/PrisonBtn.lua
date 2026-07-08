--[[ 
    监狱
]]

local PrisonBtn = class("PrisonBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function PrisonBtn:create(param)
    local btn = PrisonBtn.new(param)
    btn:initBtn()    
    return btn
end
 
function PrisonBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()

    -- 监狱
    self:addBtn({
        icon = "icon_prison.png",
        text = "164864", -- 164864=监狱
        callback = function()
            self:hideSelf()

            if DynamicResourceController2:call("checkDynamicResource", "newHero") and not CCCommonUtilsForLua:call("isTmpZipFileExist", "newHero") then
                -- [awen] 英雄新界面
                if isFunOpenByKey("hero_newUI2") then
                    local view = Drequire("game.hero.NewUI_v2.HeroListView"):create(2)
                    PopupViewController:call("addPopupInView", view)
                else
                    local HeroManager = require("game.hero.HeroManager")
                    local prisonInfo = HeroManager.getPrisonerInfo()
                    if table_is_empty(prisonInfo) then
                        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164933"))
                    else
                        local lua_path = "game.hero.HeroPrisonView"
                        package.loaded[lua_path] = nil
                        require(lua_path)
                        HeroPrisonView:create()
                    end
                end
            else
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("169633"))
            end
        end
    })
    
end

return PrisonBtn