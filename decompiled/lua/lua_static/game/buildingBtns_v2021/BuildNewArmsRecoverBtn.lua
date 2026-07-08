--庇护所
local BuildNewArmsRecoverBtn = class("BuildNewArmsRecoverBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))
function BuildNewArmsRecoverBtn:create(param)
    local btn = BuildNewArmsRecoverBtn.new(param)
    btn:initBtn()    
    return btn
end

function BuildNewArmsRecoverBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()

    local qid = QueueController:call("getMinTimeQidByType", QueueType.TYPE_NEWARMY_CURE)
    if qid == QID_MAX then
        -- 恢复
     
        
        local timeState,timeInfo = require("game.Glory6.Glory6Manager").checkEndTime()
      
        if timeState ~= -1 then
            if timeState ~= 0 then 
                 self:addBtn({
                icon = "glory6Cure.png",
                text = "5000077", -- 5000077=恢复
                endTime = timeInfo,
                btnKey = "glory6Cure",
                callback = function()
                    self:hideSelf()

                    local view = Drequire("game.Glory6.Glory6NewArmyCureView"):create(self.buildKey)
                    PopupViewController:addPopupInView(view)
                end,
            }) 
            end 
           
        else 
                self:addBtn({
                icon = "glory6Cure.png",
                text = "5000077", -- 5000077=恢复
                callback = function()
                    self:hideSelf()

                    local view = Drequire("game.Glory6.Glory6NewArmyCureView"):create(self.buildKey)
                    PopupViewController:addPopupInView(view)
                end,
            })
        end 
        
    end

    self:addExtensionBtn()

end

return BuildNewArmsRecoverBtn