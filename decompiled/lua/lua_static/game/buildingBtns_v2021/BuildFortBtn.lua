--战争堡垒
local BuildFortBtn = class("BuildFortBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function BuildFortBtn:create(param)
    local btn = BuildFortBtn.new(param)
    btn:initBtn()    
    return btn
end

function BuildFortBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()
    
    -- 建造
    self:addBtn({
        icon = "icon_trap.png",
        text = "102277",    --102277=建造
        btnKey = "soldier",
        needGuide = true,
        callback = function()
            self:hideSelf()
            
            CCSafeNotificationCenter:postNotification(GUIDE_INDEX_CHANGE, CCString:create(string.format("BU_%d_soldier", self.buildType)))
            local serverType = GlobalData:call("shared"):getProperty("serverType")
            if serverType == ServerType.SERVER_DRAGON_BATTLE_GLOBAL then
                CCSafeNotificationCenter:postNotification("msg_dragon_worldcup_train")
                return
            end
            if CCCommonUtilsForLua:call("isFunOpenByKey", "SoldierRecruitment_NewUi") then 
                local view = Drequire("game.productionSoldier.ProductionSoldierView_v2025"):create(tonumber(self.buildKey))
                PopupViewController:call("addPopupInView", view)
            else 
                local view = Drequire("game.productionSoldier.ProductionSoldierView"):create(tonumber(self.buildKey))
                PopupViewController:call("addPopupInView", view)
            end 
            LogController:sendUserBehaviorEvent("building", 2, CC_ITOA(self.buildType), "train")
        end
    })

    self:addExtensionBtn()

end

return BuildFortBtn