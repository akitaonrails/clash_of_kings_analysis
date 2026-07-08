--[[ 
    墓地
]]

local GraveyardBtn = class("GraveyardBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function GraveyardBtn:create(param)
    local btn = GraveyardBtn.new(param)
    btn:initBtn()    
    return btn
end
 
function GraveyardBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()

    -- 墓地
    self:addBtn({
        icon = "icon_graveyard.png",
        text = "164865", -- 164865=墓地
        callback = function()
            self:hideSelf()

            if DynamicResourceController2:call("checkDynamicResource", "newHero") and not CCCommonUtilsForLua:call("isTmpZipFileExist", "newHero") then
                -- [awen] 英雄新界面
                if isFunOpenByKey("hero_newUI2") then
                    local view = Drequire("game.hero.NewUI_v2.HeroListView"):create(3)
                    PopupViewController:call("addPopupInView", view)
                else
                    local HeroManager = require("game.hero.HeroManager")
                    local flag = false
                    for k,v in pairs(HeroManager.getHeroInfo()) do
                        if v.state == HeroState.Dead then
                            flag = true
                            break
                        end
                    end
                    if flag then
                        local lua_path = "game.hero.HeroGraveView"
                        package.loaded[lua_path] = nil
                        require(lua_path)
                        HeroGraveView:create("53500")
                    else
                        CCCommonUtilsForLua:call("flyHint", "", "", getLang("164934"))
                    end
                end
            else
                CCCommonUtilsForLua:call("flyHint", "", "", getLang("169633"))
            end
        end
    })
end

return GraveyardBtn