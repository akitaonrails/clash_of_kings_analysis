local VoidBattlefieldTaskCell =
    class(
    "VoidBattlefieldTaskCell",
    function()
        return cc.Layer:create()
    end
)

VoidBattlefieldTaskCell.__index = VoidBattlefieldTaskCell

function VoidBattlefieldTaskCell:create(idx)
    local ret = VoidBattlefieldTaskCell.new()
    require("game.VoidBattlefield.VoidBattlefieldTaskCell_ui"):create(ret)
    return ret
end

function VoidBattlefieldTaskCell:refreshCell(info, idx)
    self.m_info = info
    -- 图标
    local strPic = self.m_info.picId .. ".png"
    local frameIcon = CCLoadSprite:call("loadResource", strPic)
    self.ui.m_icon:setSpriteFrame(frameIcon)
    self.ui.m_icon:setScale(0.8)
    self.ui.m_desLabel1:setColor(cc.c3b(236, 220, 170))

    if self.m_info.desc == "4514095" then
        self.ui.m_desLabel1:setString(_lang_1(self.m_info.desc, self.m_info.p1))
        self.ui.m_numLabel:setString(self.m_info.v1 .. "/" .. self.m_info.p1)
        self:setProgress(self.m_info.v1, self.m_info.p1)
        self.ui.m_progressNode:setVisible(true)
    elseif self.m_info.desc == "4514096" then
        self.ui.m_desLabel1:setString(_lang_1(self.m_info.desc, self.m_info.troopMin))
        self.ui.m_progressNode:setVisible(false)
        if tonumber(self.m_info.sendPoint)  < tonumber(self.m_info.troopMin) then
            self.ui.m_desLabel1:setColor(cc.c3b(239, 12, 0))
        end
    else 
        self.ui.m_desLabel1:setString(_lang_2(self.m_info.desc, self.m_info.p1, self.m_info.troopMin))
        self.ui.m_numLabel:setString(self.m_info.v1 .. "/" .. self.m_info.p1)
        self:setProgress(self.m_info.v1, self.m_info.p1)
        self.ui.m_progressNode:setVisible(true)
        if tonumber(self.m_info.sendPoint)  < tonumber(self.m_info.troopMin) then
            self.ui.m_desLabel1:setColor(cc.c3b(239, 12, 0))
        end
    end

    -- 已领取置灰
    if tonumber(self.m_info.rewardStatus) == 2 then
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprBox, true)
    else
        CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_sprBox, false)
    end
end

function VoidBattlefieldTaskCell:setProgress(num1, num2)
    local pro = tonumber(num1) / tonumber(num2)
    if pro > 1 then
        pro = 1
    elseif pro < 0 then
        pro = 0
    else 
    end
    self.ui.m_progress:setScaleX(pro)
end

function VoidBattlefieldTaskCell:onEnterFrame()
end

function VoidBattlefieldTaskCell:onEnter()
end

function VoidBattlefieldTaskCell:onExit()
end

function VoidBattlefieldTaskCell:onRewardButtonClick()
    local params = {
        rewardId = self.m_info.rewardId,
        rewardStatus = self.m_info.rewardStatus
    }
    local view = Drequire("game.VoidBattlefield.VoidBattlefieldTaskRewardView"):create(params)
    PopupViewController:call("addPopupView", view)
end

return VoidBattlefieldTaskCell
