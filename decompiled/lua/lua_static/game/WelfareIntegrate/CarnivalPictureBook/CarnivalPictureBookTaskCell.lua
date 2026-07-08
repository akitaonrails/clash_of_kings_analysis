-- 狂欢绘本 任务页面Cell

local CarnivalPictureBookTaskCell = class("CarnivalPictureBookTaskCell", function()
    return cc.Layer:create()
end)

function CarnivalPictureBookTaskCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"CarnivalPictureBookTaskCell.ccbi",0,nil,true,
    {"onClickGetTask", "onClickGetReward"})
    self.cpbCtl = require("game.WelfareIntegrate.CarnivalPictureBook.CarnivalPictureBookController"):getInstance()
end

function CarnivalPictureBookTaskCell:refreshCell( info, idx )
    self.info = info
    self.idx = idx
    self.taskId = info.taskId
    local process = atoi(info.process)
    local targetNum = atoi(info.targetNum)
    if atoi(info.task_type) == 53 or atoi(info.task_type) == 161 then
        -- 任务类型53  后端是使用加速多少秒，前端要转换
        process = math.floor(process/60)
        targetNum = math.floor(targetNum/60)
    end
    self.ui.m_title:setString(getLang(info.name, targetNum))
    self.ui.m_taskDes:setString(string.format("%d/%d", process, targetNum))
    self.ui.m_lblTaskFinish:setString(getLang("9461630"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetTask, getLang("9461628")) 
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGetReward, getLang("9461629"))  
    self.ui.m_btnGetTask:setVisible(atoi(info.process) < atoi(info.targetNum))
    self.ui.m_btnGetReward:setVisible(atoi(info.process) >= atoi(info.targetNum) and info.finishCount == "0")
    self.ui.m_lblTaskFinish:setVisible(atoi(info.process) >= atoi(info.targetNum) and info.finishCount == "1")

    self.ui.m_iconSpNode:removeAllChildren()
	self.ui.m_iconNumLabel:setString("")
    XEvtTimer:getRewardById(info.rewardId, function(rwdData)
		if #rwdData > 0 then
			local data = rwdData[1]
			local itemData = {}
			itemData.type = 0
			itemData.itemId = data.value.id
			itemData.desScale = 1
			itemData.num = atoi(data.value.num)
			LibaoCommonFunc.createItemInfoShow(itemData, self.ui.m_iconSpNode, 75, nil, self.ui.m_iconNumLabel, nil, self.isReceive)
		end
	end)
end

function CarnivalPictureBookTaskCell:onClickGetTask()
    local tp = self.info.task_go_type
    local tid = self.info.task_go
    if tid == "" or tid == nil then
        tid ="0"
    end
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(tp,tid)
end

function CarnivalPictureBookTaskCell:onClickGetReward()
    self.cpbCtl:reqReward(2, 0, self.taskId)
end

return CarnivalPictureBookTaskCell