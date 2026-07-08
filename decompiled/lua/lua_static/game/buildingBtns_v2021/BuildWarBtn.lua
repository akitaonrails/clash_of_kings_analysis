--战争大厅
local BuildWarBtn = class("BuildWarBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function BuildWarBtn:create(param)
    local btn = BuildWarBtn.new(param)
    btn:initBtn()    
    return btn
end

function BuildWarBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()
    
    -- 联盟战争
    self:addBtn({
        icon = "allianceWar.png",
        text = "115190",    --115190=联盟战争
        callback = function()
            self:hideSelf()
            
            local dict = CCDictionary:create()
            dict:setObject(CCString:create("AllianceWarView"), "name")
            LuaController:call("openPopViewInLua", dict)
        end
    })

    -- 军衔兑换
    if isFunOpenByKey("wr_switch") and GlobalData:call("shared"):getProperty("serverType") ~= ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
        self:addBtn({
            icon = "btnArmedItemShop.png",
            text = "171049",    --171049=军衔兑换
            btnKey = "armedItemShop",
            callback = function()
                self:hideSelf()
    
                if isFunOpenByKey("wr_skill_on") then
                    local view = myRequire("game.MilitaryRank.ArmedItemsShopEnterView").create()
                    PopupViewController:call("addPopupInView", view)
                else
                    CCCommonUtilsForLua:call("flyHint", "", "", getLang("137782"))
                end
            end
        })
    end

    -- 王国集结
    if isFunOpenByKey("kingdom_building_miracle") then
        self:addBtn({
            icon = "btnArmedItemShop.png",
            text = "165056",    --165056=王国集结
            callback = function()
                self:hideSelf()
    
                local dict = CCDictionary:create()
                dict:setObject(CCString:create("AllianceWarView"), "name")
                dict:setObject(CCInteger:create(0), "initTab")
                dict:setObject(CCInteger:create(-1), "side")
                dict:setObject(CCInteger:create(1), "specialMass")
                LuaController:call("openPopViewInLua", dict)
            end
        })
    end

    self:addExtensionBtn()

end

return BuildWarBtn