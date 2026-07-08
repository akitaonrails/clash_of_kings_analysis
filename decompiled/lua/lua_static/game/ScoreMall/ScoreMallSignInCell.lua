-- @Author:fenghaibin 
-- @Date: 2021-04-09
-- @Description: 积分商城 签到cell

local ScoreMallSignInCell = class("ScoreMallSignInCell", cc.TableViewCell)
function ScoreMallSignInCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ScoreMallSignInCell.ccbi",0,nil,true,
    {'onClickBtnGet'})
end

function ScoreMallSignInCell:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.ScoreMall.ScoreMallMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end

function ScoreMallSignInCell:refreshCell( info, idx )
    self.idx = idx
    local rwdData = self:getMgrIns():getRewards(info.rewardId)
    --奖励物品
    self.ui.m_itemNode:removeAllChildren()
    local n1 = utils.getMultiRewardNode(rwdData.data,{420,"icon_kuang.png",
        75,90,1,{cc.c3b(255, 255, 255),18} , 6})
    self.ui.m_itemNode:addChild(n1)

    local btnStrId = info.status == '0' and '138029' or '164236'
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGet, getLang(btnStrId))
    self.ui.m_btnGet:setEnabled(info.status == '0' and info.cur == info.target)

    local taskTxtId = self:getMgrIns():getTaskNameById(info.taskId)
    self.ui.m_headTxt:setString(getLang(taskTxtId))
    self.m_taskId = info.taskId

    local taskTxtDes = luaXmlController:getPropByIdGroup("integral_mall_task", info.taskId, "task_description")
    if not string.isNilOrEmpty(taskTxtDes) then
        self.ui.m_taskDes:setString(getLang(taskTxtDes))
    else
        self.ui.m_taskDes:setString("")
    end
end

function ScoreMallSignInCell:onClickBtnGet()
    self.ui.m_btnGet:setEnabled(false)
    self:getMgrIns():reqRwdData(self.m_taskId)
end

return ScoreMallSignInCell