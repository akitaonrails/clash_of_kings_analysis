--[[
    TiandaoBoxCell
    勤劳宝箱Cell
]]

local TiandaoBoxController = require("game.WelfareIntegrate.tiandaoBox.TiandaoBoxController")


local TiandaoBoxCell = class("TiandaoBoxCell", function()
    return cc.Layer:create()
end)


function TiandaoBoxCell:create(idx)
    local view = TiandaoBoxCell.new()
    Drequire("game.WelfareIntegrate.tiandaoBox.TiandaoBoxCell_ui"):create(view, 0)
    if view ~= nil and view:initView() then
        return view
    end
end

function TiandaoBoxCell:initView()
    self.ui.m_getBtn:setVisible(false)
    self.ui.m_gotoBtn:setVisible(false)
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang("105036"))     -- 105036=领取奖励
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoBtn, getLang("9700322"))   -- 9700322=前往
    return true
end

function TiandaoBoxCell:refreshCell(cellInfo , idx)
    self.m_data = cellInfo

    if not self.m_data then
        return
    end

    -- id="41710001" name="10200046" missionType="7" needTimes="3" isOpen="1" itemNum="3" day="1" index="1" task_go_type="2" task_go="2"
    self.ui.m_desLabel:setString(getLang(self.m_data.name, self.m_data.needTimes))
    self.ui.m_numLabel:setString(self.m_data.value.."/"..self.m_data.needTimes)
    self.ui.m_iconNumLabel:setString(self.m_data.itemNum)
    local payed = TiandaoBoxController.getInstance().m_payed
    local icon_name = payed and "lijingtuzhi_box94.png" or "qinzheng_box94.png"
    self.ui.m_boxIcon:setSpriteFrame(CCLoadSprite:call("loadResource", icon_name))

    -- state  false-前往; true-领奖
    -- status 任务状态，0-初始状态，1-达到条件能领奖，2-已领取奖励
    self.ui.m_getBtn:setVisible(self.m_data.status == 1 or self.m_data.status == 2)
    self.ui.m_getBtn:setEnabled(self.m_data.status == 1)
    self.ui.m_gotoBtn:setVisible(self.m_data.status == 0)

    if payed then
        self:makeParticle()
    else
        self.ui.m_boxIcon:removeAllChildren()
    end
end

function TiandaoBoxCell:makeParticle()
    self.ui.m_boxIcon:removeAllChildren()
    local rootPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
    local plistPath = rootPath .. "baoxiang6.plist"
    local particle = ParticleController:call("createParticleForLua", plistPath)
    if particle then
        particle:setPosition(47, 55)
        -- particle:setContentSize(999999,9999999)
        self.ui.m_boxIcon:addChild(particle)
    end
end

function TiandaoBoxCell:onClickGetBtn()
    self.ui.m_getBtn:setEnabled(false)
    TiandaoBoxController.getInstance():getTaskReward(self.m_data.id)
end

function TiandaoBoxCell:onClickGotoBtn()
    -- self.m_data.task_go_type 跳转类型
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.m_data.task_go_type, self.m_data.task_go)
end

return TiandaoBoxCell