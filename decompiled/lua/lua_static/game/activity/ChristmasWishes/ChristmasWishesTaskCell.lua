-- @Author:fenghaibin 
-- @Date: 2019-12-10
-- @Description: 圣诞祝福-圣诞赠礼cell

local ChristmasWishesTaskCell = class("ChristmasWishesTaskCell",
    function()
        return cc.Layer:create()
    end
)
ChristmasWishesTaskCell.__index = ChristmasWishesTaskCell
local iconCellWidth = 80
local lineNums = 5
local LibaoCommonFunc = Drequire("game.LiBao.LibaoCommonFunc")

function ChristmasWishesTaskCell:create(idx)
    local ret = ChristmasWishesTaskCell.new()
    Drequire("game.activity.ChristmasWishes.ChristmasWishesTaskCell_ui"):create(ret)
    ret.ctl = require("game.activity.ChristmasWishes.ChristmasWishesController").getInstance()
    ret:initOffset()
    return ret
end
function ChristmasWishesTaskCell:refreshCell(info , idx)
    self.info = info
    -- if table.isNilOrEmpty(self.info.rwdData) then
    --     cclog("ERROR:ChristmasWishesTaskCell rwdData is nil!!!")
    --     return
    -- end
    
    local rewardNum = #self.info.rwdData
    local offset = 0
    if rewardNum > 0 then
        offset = math.floor((rewardNum -1)/lineNums) * iconCellWidth
    end

    self.ui.m_bg1:setContentSize(cc.size(self.bg1Size.width, self.bg1Size.height + offset))
    self.ui.m_pLabelDes:setPositionY(self.namePosY + offset)
    self.ui.m_pLabelProcess:setPositionY(self.namePosY + offset)

    local taskName = self:ReadTaskGroupData("task_dialog")
    self.ui.m_pLabelDes:setString(getLang(taskName, self.info.targetNum))
    self.ui.m_pLabelProcess:setString(getLang("160022") .. self.info.process .. "/" .. self.info.targetNum)


    local curNum = tonumber(self.info.process)
    local maxNum = tonumber(self.info.targetNum)
    if curNum >= maxNum then
        self.ui.m_getButton:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("9200713")) --已发放
    elseif self.ctl:isTaskTimeEnd() then
        self.ui.m_getButton:setEnabled(false)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("108805")) --已过期
    else
        self.ui.m_getButton:setEnabled(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("176037")) --前往
    end

    --奖励物品
    self.ui.m_iconNode:removeAllChildren()
    local n1 = utils.getMultiRewardNode(self.info.rwdData.data,{420,"icon_kuang.png",
            80,100,1,{cc.c3b(255, 255, 255),18} , 6})
    self.ui.m_iconNode:addChild(n1)
end

function ChristmasWishesTaskCell:onGetButtonClick()
    self.jump_type = self:ReadTaskGroupData("task_go_type")
    self.jumpTarget = self:ReadTaskGroupData("task_go")
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.jump_type,self.jumpTarget)
    -- CCCommonUtilsForLua.jumpToTarget("1", "419000")
end

function ChristmasWishesTaskCell:initOffset()
    self.bg1Size = self.ui.m_bg1:getContentSize()
    self.namePosY = self.ui.m_pLabelDes:getPositionY()
    self.itemNodeSize = self.ui.m_iconNode:getContentSize()
end

function ChristmasWishesTaskCell:ReadTaskGroupData(item)
    return CCCommonUtilsForLua:call("getPropByIdGroup", "christmas_lottery_task", self.info.taskId, item)
end

return ChristmasWishesTaskCell