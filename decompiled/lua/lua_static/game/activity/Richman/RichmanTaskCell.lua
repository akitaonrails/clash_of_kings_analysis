-- @Author:fenghaibin 
-- @Date: 2022-01-18
-- @Description: cok大富翁活动 成就任务页面cell

local RichmanTaskCell = class("RichmanTaskCell", cc.TableViewCell)

function RichmanTaskCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"RichmanTaskCell.ccbi",0,nil,true,
    {'onClickGet'})
end

function RichmanTaskCell:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.Richman.RichmanMgr").getInstance()
    end
    return self.m_mgrIns
end

function RichmanTaskCell:refreshCell( info, idx )
    self.m_info = info
    local rwdData = self:getMgrIns():getRewards(info.rewardId)

    local taskTbl = string.split(info.task_dialog, ';')
    self.ui.m_pLabelDes:setString(getLang(taskTbl[1], taskTbl[2], taskTbl[3], taskTbl[4], taskTbl[5]))
    -- 102173={0}/{1}
    self.ui.m_pLabelProcess:setString(getLang('102173', info.cur, info.target))
    local canGet = atoi(info.cur) >= atoi(info.target)
    self.ui.m_getBtn:setEnabled(canGet and info.status == '0')
    local btnStr = info.status == '0' and '351381' or '140238'
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getBtn, getLang(btnStr))

    --奖励物品
    self.ui.m_iconNode:removeAllChildren()
    local n1 = utils.getMultiRewardNode(rwdData.data,{350,"icon_kuang.png",
            60,100,1,{cc.c3b(255, 255, 255),18} , 6})
    self.ui.m_iconNode:addChild(n1)
end

function RichmanTaskCell:onClickGet()
    if atoi(self.m_info.cur) >= atoi(self.m_info.target) then
        self:getMgrIns():reqTaskReward( self.m_info.taskId )
    end
end

return RichmanTaskCell