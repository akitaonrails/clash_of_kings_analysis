--[[ 
    新合服活动：预备作战
 ]]
local MergeServerMainView = class("MergeServerMainView", PopupBaseView)

function MergeServerMainView:create()
    local view = MergeServerMainView.new()
    Drequire("game.activity.MergeServerActivity.MergeServerMainView_ui"):create(view, 0)
    if view:initView() then
        return view
    end
end

function MergeServerMainView:initView()
    self.msaCtl = require("game.activity.MergeServerActivity.MergeServerController").getInstance()
    self.msaCtl:reqData()
    self.ui.m_dialogDesc:setString(getLang("561075"))   --561075=我会用火焰和鲜血，拿回属于我的东西！
    self.ui.m_titleLbl:setString(getLang("561000"))     --561000=预备作战
    self.ui.m_infoNode:setVisible(false)

    self.v_listPosY = self.ui.m_nodeList:getPositionY()
    self:showDialogAni()
    return true
end

function MergeServerMainView:showDialogAni()
    self.ui.m_dialogNode:setScale(0)
    self.ui.m_dialogNode:setVisible(true)
    local scaleTo1 = cc.ScaleTo:create(0.4, 1)
    local scaleTo2 = cc.ScaleTo:create(0.4, 0)
    self.ui.m_dialogNode:stopAllActions()
    self.ui.m_dialogNode:runAction(cc.Sequence:create(scaleTo1, cc.DelayTime:create(1.5), scaleTo2))
end

function MergeServerMainView:updateUI(day)
    self.task_data = {}
    local _xmlData = CCCommonUtilsForLua:getGroupByKey("new_merge_activity_page")
    for k, v in pairs(_xmlData or {}) do
        if atoi(v.task_day) == day then
            table.insert(self.task_data, v)
        end
    end
    table.sort(self.task_data, function(a, b)
        return atoi(a.index) > atoi(b.index)
    end)
    CCLoadSprite:call("loadDynamicResourceByName", "NeutralKing")--矿脉图标
    local _count = 0
    for i=1, 3 do
        if self.task_data[i] then
            _count = _count + 1
            self.ui["m_task"..i]:setVisible(true)
            self.ui["m_iconNode"..i]:removeAllChildren()
            local spr = CCLoadSprite:createSprite(self.task_data[i].icon .. ".png")
            if spr then
                CCCommonUtilsForLua:call("setSpriteMaxSize", spr, 60, true)
                self.ui["m_iconNode"..i]:addChild(spr)
            end
            self.ui["m_gotoBtn"..i]:setVisible(false)
            self.ui["m_name"..i]:setString(getLang(self.task_data[i].name))
            if FunBuildController:call("getMainCityLv") < atoi(self.task_data[i].lv_limit) then
                self.ui["m_state"..i]:setString(getLang("561015", self.task_data[i].lv_limit))
                self.ui["m_state"..i]:setColor(cc.c3b(255, 35, 35))
            elseif self.task_data[i].go_type == "8" then
                local obj = ActivityController:call("getInstance"):call("getActObj", self.task_data[i].go)
                if obj then
                    local startTime = obj:getProperty("startTime")
                    local endTime = obj:getProperty("endTime")
                    local now = getWorldTime()
                    if now < startTime or now > endTime then
                        self.ui["m_state"..i]:setString(getLang("102517"))
                        self.ui["m_state"..i]:setColor(cc.c3b(255, 35, 35))
                    elseif now > startTime or now < endTime then
                        self.ui["m_state"..i]:setString(getLang("103120"))
                        self.ui["m_state"..i]:setColor(cc.c3b(91, 202, 1))
                        self.ui["m_gotoBtn"..i]:setVisible(true)
                    end
                else
                    self.ui["m_state"..i]:setString(getLang("102517"))
                    self.ui["m_state"..i]:setColor(cc.c3b(255, 35, 35))
                end
            else
                self.ui["m_state"..i]:setString(getLang("106228"))
                self.ui["m_state"..i]:setColor(cc.c3b(91, 202, 1))
                self.ui["m_gotoBtn"..i]:setVisible(true)
            end
        else
            self.ui["m_task"..i]:setVisible(false)
        end
    end

    if self.m_scrollView == nil then
        self.m_scrollView = cc.ScrollView:create()
        self.m_scrollView:ignoreAnchorPointForPosition(true)
        self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
        self.m_scrollView:setBounceable(true)
        self.m_scrollView:setClippingToBounds(true)
        self.ui.m_nodeList:addChild(self.m_scrollView)
    
        self.m_scrollContent = cc.Node:create()
        self.m_scrollView:addChild(self.m_scrollContent)
    end
    
    local _viewSize = self.ui.m_nodeList:getContentSize()
    local _offsetHeight = 0
    if _count < 3 then
        _offsetHeight = (3 - _count) * 50
    end
    _viewSize.height = _viewSize.height + _offsetHeight
    local _labelDesc = cc.Label:createWithSystemFont(getLang(self.task_data[1].dialog), "Helvetica", 20, cc.size(_viewSize.width,0))
    _labelDesc:setColor(cc.c3b(184, 172, 132))
    _labelDesc:setDimensions(_viewSize.width, 0)
    _labelDesc:setAnchorPoint(cc.p(0, 0))

    local _height = _labelDesc:getContentSize().height
    _labelDesc:setPosition(cc.p(0, -_height))

    self.m_scrollContent:removeAllChildren()
    self.m_scrollContent:addChild(_labelDesc)
    self.m_scrollContent:setPosition(cc.p(0, _height))
    self.m_scrollContent:setAnchorPoint(cc.p(0, 1))
    self.m_scrollView:setViewSize(_viewSize)
    self.m_scrollView:setContentSize(cc.size(_viewSize.width, _height))
    self.m_scrollView:setContentOffset(cc.p(0, _viewSize.height - _height))
    self.ui.m_nodeList:setPositionY(self.v_listPosY - _offsetHeight)
end

function MergeServerMainView:reqDataBack()
    self.curDay = self.msaCtl.currDay
    self.maxDay = self.msaCtl.maxDay
    if self.curDay > self.maxDay then
        self.curDay = self.maxDay
    end
    local function select(cell)
        if self.lastDay == cell:getDay() then
            self.lastCell = cell
            return true
        else
            return false
        end
    end
    local data = {}
    for i = 1, self.maxDay do
        table.insert(data, { 
            day = i,
            selectCb = select
        })
    end
    self.m_cellSize = #data
    self.ui:setTableViewDataSource("m_listTableView", data)
    self.lastCell = self.ui.m_listTableView:cellAtIndex(self.curDay - 1)
    if not self.lastCell then
        self.lastCell = self.ui.m_listTableView:cellAtIndex(0)
    end
    self.lastDay = self.curDay
    self.m_listWidth = self.ui.m_listNode:getContentSize().width
    self.m_cellWidth = self.lastCell:getContentSize().width
    self:tableCellTouched(nil, self.lastCell)
end

function MergeServerMainView:onEnter()
    registerScriptObserver(self, self.reqDataBack, "MergeServerPrepareTaskView:refreshUI")

    local function onGetRewardDetailBack(ref)
		local rewardId = ""
		if ref then rewardId = ref:getCString() end
		if self.m_requestedRewardId and self.m_requestedRewardId == rewardId then
			self.m_requestedRewardId = ""
			self:setReward(rewardId)
		end
	end
	local handler = self:registerHandler(onGetRewardDetailBack)
	CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
end

function MergeServerMainView:onExit()
    unregisterScriptObserver(self, "MergeServerPrepareTaskView:refreshUI")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
end

function MergeServerMainView:tableCellTouched(tab, cell)
    if cell and cell.day then
        local day = cell:getDay()
        if day <= self.curDay then
            if self.lastCell then
                self.lastCell:unSelect()
            end
            self.lastCell = cell
            self.lastDay = day
            cell:select()

            self:setListTableOffset(day)
            self:updateUI(day)
        else
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("169743")) -- 169743=未解锁
        end
    end
end

function MergeServerMainView:setListTableOffset(index)
    local index_ = tonumber(index) or 0
    if 1 <= index_ and index_ <= self.m_cellSize then
        local offsetX = (self.m_listWidth - self.m_cellWidth) / 2 - (index_ - 1) * self.m_cellWidth -- 默认居中
        if index_ == 1 or index_ == 2 then
            offsetX = 0 --前两个不用动
        elseif index_ == self.m_cellSize or index_ == self.m_cellSize - 1 then
            offsetX = self.m_listWidth - self.m_cellSize * self.m_cellWidth --后两个靠右
        end
        self.ui.m_listTableView:setContentOffset(cc.p(offsetX, 0))
    end
end

function MergeServerMainView:setReward(rewardId)
	local reward = GlobalData:call("getCachedRewardData", tostring(rewardId))
	local rewardData = arrayToLuaTable(reward)
	if #rewardData > 0 then
		self.ui:setTableViewDataSource("m_listRewardView", rewardData)
	else
		self.m_requestedRewardId = rewardId
		GlobalData:call("requestRewardData", rewardId)
	end
end

function MergeServerMainView:onClickClaim()
    if self.m_taskUuid then
        self.msaCtl:reqTaskReward(self.m_taskUuid)
    end
end

function MergeServerMainView:onClickClose()
    self:call("closeSelf")
end

function MergeServerMainView:onClickDesc()
    local des = "561074"
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang(des))
    PopupViewController:call("addPopupView", view)
end

function MergeServerMainView:onCilckGoto1()
    self:call("closeSelf")
    CCCommonUtilsForLua.jumpToTarget(self.task_data[1].go_type, self.task_data[1].go)
end

function MergeServerMainView:onCilckGoto2()
    self:call("closeSelf")
    CCCommonUtilsForLua.jumpToTarget(self.task_data[2].go_type, self.task_data[2].go)
end

function MergeServerMainView:onCilckGoto3()
    self:call("closeSelf")
    CCCommonUtilsForLua.jumpToTarget(self.task_data[3].go_type, self.task_data[3].go)
end

return MergeServerMainView
