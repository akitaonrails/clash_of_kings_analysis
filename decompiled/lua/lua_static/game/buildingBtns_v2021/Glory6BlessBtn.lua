--祷告礼堂
local Glory6BlessBtn = class("Glory6BlessBtn", Drequire("game.buildingBtns_v2021.BuildingAddBtn"))

function Glory6BlessBtn:create(param)
    local btn = Glory6BlessBtn.new(param)
    btn:initBtn()    
    return btn
end

function Glory6BlessBtn:initBtn()
    self.buildKey = self.param:valueForKey("buildKey"):intValue()

    -- 详情
    self:addDetailBtn()

    -- 升级/加速
    self:addUpgradeOrSpeedBtn()
    
    --强化
    local callback = function()
        self:hideSelf()
        local view = Drequire("game.Glory6.Glory6StrengthenView"):create()
        PopupViewController:addPopupInView(view)
    end
    local Glory6Manager = require("game.Glory6.Glory6Manager")    
    local showRedPoint = Glory6Manager.chechShowRedPoint()

    -- 强化按钮
    self:addBtn({
        icon = "glory6Improve.png",
        text = "5000030",    --5000030=强化
        btnKey = "science",
        redpoint = showRedPoint,
        callback = callback
    })
    
    --转化
    if isFunOpenByKey("tower_transfer") then
        local callback2 = function()
            self:hideSelf()
            local view = Drequire("game.Glory6.Glory6SkillChangeView"):create()
            if view then
                PopupViewController:addPopupInView(view)
            end
        end
        
        -- 转化按钮
        self:addBtn({
            icon = "Glory6SkillTransfer.png",
            text = "101725",    --101725=转化
            btnKey = "science",
            callback = callback2
        })
        -- self:addBtn("Glory6SkillTransfer.png", "101725", callback2)
    end
end

return Glory6BlessBtn