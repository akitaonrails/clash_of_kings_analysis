-- @Author:fenghaibin 
-- @Date: 2019-11-29
-- @Description: 黄金探宝-石灵试炼cell

local GoldDigTreasureTaskCell = class("GoldDigTreasureTaskCell",
    function()
        return cc.Layer:create()
    end
)
GoldDigTreasureTaskCell.__index = GoldDigTreasureTaskCell
local iconCellWidth = 80
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function GoldDigTreasureTaskCell:create(idx)
    local ret = GoldDigTreasureTaskCell.new()
    Drequire("game.activity.GoldDigTreasure.GoldDigTreasureTaskCell_ui"):create(ret)
    ret.ctl = require("game.activity.GoldDigTreasure.GoldDigTreasureController").getInstance()
    ret:initOffset()
    return ret
end
function GoldDigTreasureTaskCell:refreshCell(info , idx)
    self.info = info
    if table.isNilOrEmpty(self.info.rwdData) then
        cclog("ERROR:GoldDigTreasureTaskCell rwdData is nil!!!")
        return
    end
    
    local rewardNum = #self.info.rwdData
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    end

    self.ui.m_bg1:setContentSize(cc.size(self.bg1Size.width, self.bg1Size.height + offset))
    self.ui.m_pLabelDes:setPositionY(self.namePosY + offset)
    self.ui.m_pLabelProcess:setPositionY(self.namePosY + offset)

    local taskName = CCCommonUtilsForLua:call("getPropByIdGroup", "dig_treasure_task", self.info.taskId, "task_dialog")
    self.ui.m_pLabelDes:setString(getLang(taskName, self.info.targetNum))
    self.ui.m_pLabelProcess:setString(getLang("160022") .. self.info.process .. "/" .. self.info.targetNum)

    self.ui.m_getButton:setVisible(true)
    self.ui.m_gotoButton:setVisible(false)
    local curNum = tonumber(self.info.process)
    local maxNum = tonumber(self.info.targetNum)
    if curNum >= maxNum then
        if self.info.finishCount == "0" then
            self.ui.m_getButton:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("101313")) -- 101313=领取
        else
            self.ui.m_getButton:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("101312")) -- 101312=已领取
        end
    elseif self.ctl:isTaskTimeEnd() then
        self.ui.m_getButton:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("108805")) --已过期
    else
        -- self.ui.m_getButton:setEnabled(true)
        self.ui.m_getButton:setVisible(false)
        self.ui.m_gotoButton:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_gotoButton, getLang("176037")) --前往
    end

    --奖励物品
    self.ui.m_iconNode:removeAllChildren()
    local n1 = utils.getMultiRewardNode(self.info.rwdData.data,{420,"icon_kuang.png",
            80,100,1,{cc.c3b(255, 255, 255),18} , 6})
    self.ui.m_iconNode:addChild(n1)
end

function GoldDigTreasureTaskCell:onGetButtonClick()
    self.ctl:reqTaskRewards(self.info.taskId)
end

function GoldDigTreasureTaskCell:onGotoButtonClick()
    if self.ctl.m_isRefreshTask then
        return
    end
    self.jump_type = CCCommonUtilsForLua:call("getPropByIdGroup", "dig_treasure_task", self.info.taskId, "task_go_type")
    self.jumpTarget = CCCommonUtilsForLua:call("getPropByIdGroup", "dig_treasure_task", self.info.taskId, "task_go")
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.jump_type,self.jumpTarget)
    -- CCCommonUtilsForLua.jumpToTarget("7","25")
end

function GoldDigTreasureTaskCell:initOffset()
    self.bg1Size = self.ui.m_bg1:getContentSize()
    self.namePosY = self.ui.m_pLabelDes:getPositionY()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end

return GoldDigTreasureTaskCell