--7日签到好礼界面

local ReturnActTaskCell = class("ReturnActTaskCell", function () return CCTableViewCell:new() end)
function ReturnActTaskCell:create()
    local cell = ReturnActTaskCell.new()
    Drequire("game.activity.ReturnAct.ReturnActTaskCell_ui"):create(cell, 0)
    return cell
end
function ReturnActTaskCell:ctor()
   
end

function ReturnActTaskCell:refreshCell(info, idx)
    local rewardData= arrayToLuaTable(GlobalData:call("getCachedRewardData", info.rewardId))
    table.insert(rewardData,{boxProgressReward = info.boxProgressReward})
    
    self.ui:setTableViewDataSource("m_tbReward",rewardData)
    --任务描述
   
    self.ui.m_lbDesc:setString(getLang(info.dialog,info.targetNum))
    self.ui.m_lbPro:setString(info.process.."/"..info.targetNum)
    local isFinish =  tonumber(info.process) >= tonumber(info.targetNum)
    self.ui.m_btnReward:setVisible(isFinish)
    self.ui.m_btnGo:setVisible( not isFinish)
    if isFinish then
        local isReward = info.finishCount == "1"
        local rewardTitle = isReward and "681012" or  "52045095"
        self.ui.m_btnReward:setEnabled(not isReward)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnReward, getLang(rewardTitle))
    end
    self.taskInfo = info
    self.index = idx +1
end
function ReturnActTaskCell:onClickBtnGo()
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.taskInfo.goType,self.taskInfo.go)
end
function ReturnActTaskCell:onClickBtnReward()
    self.ui.m_btnReward:setEnabled(false)
    require("game.activity.ReturnAct.ReturnActCtl").getInstance():reqReward(3, self.taskInfo.taskId,self.index, self.taskInfo.day)
end
function ReturnActTaskCell:onEnter(  )
   
end
function ReturnActTaskCell:onExit(  )
  
end


return ReturnActTaskCell