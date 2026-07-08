

local SevenDayTaskCell = class("SevenDayTaskCell", function()
	return cc.Layer:create()
end)

function SevenDayTaskCell:create()
	local view = SevenDayTaskCell.new()
    view.reged = false
	Drequire("game.SevenDayTask.view.SevenDayTaskCell_ui"):create(view, 0)
	return view
end

-- info的格式
-- {
--      cur=1, 
--      target=1,
--      taskId=123,
--      title=213123,
--      des=2313123, 
--      rewardId=2342,
--      getReward= false 是否领取过奖励
-- }

function SevenDayTaskCell:refreshCell(info, idx)
    self.data = info
    self.ui.m_title:setString(getLang(self.data.title))
    --任务数量会超出目标值，这里拦截一下
    local curNum = self.data.cur
    if self.data.cur > self.data.target then 
        curNum = self.data.target
    end
    self.ui.m_des:setString(getLang(self.data.des, tostring(curNum), tostring(self.data.target)))
    self:updateView()
end

function SevenDayTaskCell:updateRewardIcon()
    self.hasGet = false
    local  rewards = arrayToLuaTable(GlobalData:call("getCachedRewardData", self.data.rewardId))
    if  table.isNilOrEmpty(rewards) then
        if self.reged == false then 
            self.reged = true
            unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
            registerScriptObserver(self, self.updateRewardIcon, MSG_GET_REWARD_DETAIL_BACK)
        end
        if not self.hasGet then
            -- GlobalData:call("shared"):call("requestRewardData", self.data.rewardId)
            self.hasGet = true
        end
    else
        if self.reged then 
            unregisterScriptObserver(self, MSG_GET_REWARD_DETAIL_BACK)
            self.reged = false
        end
        if #rewards > 1 then 
            self.ui:setTableViewDataSource("m_iconList", rewards)
        else
            self.ui.m_oneRewardContent:removeAllChildren()
            self.ui.m_iconList:setVisible(false)
            --当只有一个奖励时，直接创建一个，因为布局要求右侧对齐
            local item = Drequire("game.FestivalActivities.FestivalActivitiesRewardCell"):create()
            item:refreshCell( rewards[1] )
            item:setAnchorPoint(ccp(0.5, 0.5))
            self.ui.m_oneRewardContent:addChild(item)
        end
    end
end

function SevenDayTaskCell:updateView()
    --设置reward的图标和数量
    self:updateRewardIcon()
   
    --处理视图，显示奖励

    if self:isTaskComplete() then --任务完成
        self.ui.m_getRewardBtn:setVisible(true)
        self.ui.m_detailsBtn:setVisible(false)
        if self.data.getReward then
            self.ui.m_getRewardBtn:setEnabled(false)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("101312")) -- 101312=已领取
            self.ui.m_bgNoGet:setVisible(true)
            self.ui.m_bgCanGet:setVisible(false)
        else
            self.ui.m_getRewardBtn:setEnabled(true)
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_getRewardBtn, getLang("101313")) -- 101313=领取
            self.ui.m_bgNoGet:setVisible(false)
            self.ui.m_bgCanGet:setVisible(true)
        end
    else --任务没完成
        self.ui.m_getRewardBtn:setVisible(false)
        self.ui.m_detailsBtn:setVisible(true)
        CCCommonUtilsForLua:setButtonTitle(self.ui.m_detailsBtn, getLang("52538111")) -- 52538111=前往
        self.ui.m_bgNoGet:setVisible(true)
        self.ui.m_bgCanGet:setVisible(false)
    end
end

function SevenDayTaskCell:isTaskComplete()
    return self.data and self.data.cur >= self.data.target
end

--领取按钮点击
function SevenDayTaskCell:onGetTouch()
    if self:isTaskComplete() then --任务完成
        SevenDayTaskController.getInstance():getEvent():emit({data={taskId=self.data.taskId}, eventType = "taskGetReward"}) 
    end
end

--详情按钮点击
function SevenDayTaskCell:onGotoTouch()
    --此处做下状态判定，但通常情况下不会出现状态错误问题
    if self:isTaskComplete() then
        return
    end
    SevenDayTaskController.getInstance():getEvent():emit({data={taskId=self.data.taskId}, eventType = "goto"}) 
end

return SevenDayTaskCell