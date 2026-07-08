local AchievementTaskView = class("AchievementTaskView", cc.Node)

local AchievementTaskTitleCell =
    class(
    "AchievementTaskTitleCell",
    function()
        return cc.Layer:create()
    end
)
local AchievementTaskCell =
    class(
    "AchievementTaskCell",
    function()
        return cc.Layer:create()
    end
)
local KNIGHT_LIST_VIEW_UP = "knight.list.view.up"
local ItemH = 160
function AchievementTaskView:create(viewSize)
    local view = AchievementTaskView.new()
    Drequire("game.WelfareIntegrate.AchievementTask2026.AchievementTaskView_ui"):create(view, 1, viewSize)
    if view:initView() == false then
        return nil
    end
    return view
end

function AchievementTaskView:initView()
    CCLoadSprite:call("loadDynamicResourceByName", "uicompoent_face")
    self.control = require("game.WelfareIntegrate.AchievementTask2026.AchievementTaskController").getInstance()
    self.titleList = {}
    self.taskList = {}
    classOpenVec = {}

    self.m_tableView = cc.TableView:create(self.ui.m_infoList:getContentSize())
    self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tableView:setDelegate()
    self.m_tableView:registerScriptHandler(
        function(tab, idx)
            return self:cellSizeForTable(tab, idx)
        end,
        cc.TABLECELL_SIZE_FOR_INDEX
    )
    self.m_tableView:registerScriptHandler(
        function(tab, idx)
            return self:tableCellAtIndex(tab, idx)
        end,
        cc.TABLECELL_SIZE_AT_INDEX
    )
    self.m_tableView:registerScriptHandler(
        function(tab)
            return self:numberOfCellsInTableView(tab)
        end,
        cc.NUMBER_OF_CELLS_IN_TABLEVIEW
    )
    self.ui.m_infoList:addChild(self.m_tableView)
    return true
end

function AchievementTaskView:refreshView()
    classOpenVec = {}
    self.taskList = self.control:getTaskList()
    local hasFinished = #self.control:getFinishedList() > 0
    local openCount = hasFinished and 2 or 1 -- 可领取+推荐任务，或仅推荐任务
    for i = 1, #self.taskList do
        classOpenVec[i] = i <= openCount and 1 or 0
    end
    self.m_tableView:reloadData()
end

function AchievementTaskView:refreshGetBackView()
    self.taskList = self.control:getTaskList()
    self.m_tableView:reloadData()
end

function AchievementTaskView:updateInfoOnTouch(pObj)
    local miny = self.m_tableView:minContainerOffset().y
    local pos = self.m_tableView:getContentOffset()
    self.m_tableView:reloadData()

    local mincurry = self.m_tableView:minContainerOffset().y
    pos.y = pos.y - miny + mincurry
    self.m_tableView:setContentOffset(pos)
end

function AchievementTaskView:onEnter()
    local function callback1(pObj)
        self:updateInfoOnTouch(pObj)
    end
    local handler1 = self:registerHandler(callback1)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, KNIGHT_LIST_VIEW_UP)
    registerScriptObserver(self, self.refreshView, "MSG_AchievementTask_DATA")
    registerScriptObserver(self, self.refreshGetBackView, "MSG_AchievementTask_GETAWARD")
    self.control:reqData()
end

function AchievementTaskView:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, KNIGHT_LIST_VIEW_UP)
    unregisterScriptObserver(self, "MSG_AchievementTask_DATA")
    unregisterScriptObserver(self, "MSG_AchievementTask_GETAWARD")
end

function AchievementTaskView:cellSizeForTable(table, idx)
    if (classOpenVec[idx + 1] ~= 0) then
        local num = #self.taskList[idx + 1]
        return 640, num * ItemH + 60
    else
        return 640, 60
    end
end

function AchievementTaskView:tableCellAtIndex(table, idx)
    if (idx >= #self.taskList) then
        return
    end

    local cell = table:dequeueCell()
    if cell then
        local node = cell:getChildByTag(666)
        if node then
            node:setData(self.taskList[idx + 1], classOpenVec[idx + 1], idx + 1)
        end
    else
        cell = cc.TableViewCell:create()
        local node =
            AchievementTaskTitleCell:create(self.taskList[idx + 1], classOpenVec[idx + 1], idx + 1, self.ui.m_infoList)
        node:setTag(666)
        cell:addChild(node)
    end

    return cell
end

function AchievementTaskView:numberOfCellsInTableView(table)
    return #self.taskList or 0
end

------------------------AchievementTaskTitleCell-----------------------------

function AchievementTaskTitleCell:create(titleData, _type, idx, touchNode)
    local node = AchievementTaskTitleCell.new()
    if (node:initNode(titleData, _type, idx, touchNode)) then
        return node
    end
end

function AchievementTaskTitleCell:initNode(titleData, _type, idx, touchNode)
    local ccbUri = "AchievementTaskTitleCell.ccbi"
    local proxy = cc.CCBProxy:create()
    local node = CCBReaderLoad(ccbUri, proxy, self)
    self:addChild(node)
    self.m_touchNode = touchNode
    self.control = require("game.WelfareIntegrate.AchievementTask2026.AchievementTaskController").getInstance()
    
    self:setData(titleData, _type, idx)

    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle(eventType, x, y)
        print("touchHandle", eventType, x, y)
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

    return true
end

function AchievementTaskTitleCell:setData(data, _type, idx)
    self.m_type = _type
    self.m_idx = idx
    self.m_data = data
    self.m_listNode:removeAllChildren()

    local result = {}
    local nodeList = {}
    local curY = 0
    local height = 60
    local titleName = self.control:getTitleNameList()
    local finished_array = self.control:getFinishedList()
    local isShowFinsh = #finished_array > 0 and true or false
    local chooseState = (idx == 1 and isShowFinsh) or false
    local titleColor = chooseState and cc.c3b(246, 232, 154) or cc.c3b(188, 188, 188)
    if (self.m_type == 0) then
        self.m_jiantouSpr:setRotation(0)
    else
        -- chooseState = true
        height = #data * ItemH + 60
        self.m_jiantouSpr:setRotation(90)
        if (CCCommonUtilsForLua:call("isFlip")) then
            self.m_jiantouSpr:setRotation(-90)
        end
        local _data = {}
        
        local index = 0
        for i = 1, #data do
            local cell = AchievementTaskCell:create(data[i])
            if cell then
                cell:setScale(1)
                cell:refreshCell(data[i], i)
                cell:setTag(i)
                self.m_listNode:addChild(cell)
                if index ~= 0 then
                    curY = curY - ItemH
                end
                cell:setPositionY(curY - ItemH)
                table.insert(nodeList, cell)
                index = index + 1
            end
        end
    end
    self.m_titleLabel:setString(getLang(titleName[idx]))
    self.m_titleLabel:setColor(titleColor)
    self.m_titleBg1:setVisible(not chooseState)
    self.m_titleBg2:setVisible(chooseState)
    self.m_listBg:setContentSize(cc.size(610, height))
    self.m_mainNode:setPositionY(height)
end

function AchievementTaskTitleCell:onTouchBegan(x, y)
    self.m_touchPoint = ccp(x, y)

    if (not isTouchInside(self.m_touchNode, x, y)) then
        return false
    end

    if (isTouchInside(self.m_myTouchNode, x, y)) then
        return true
    else
        local cellVec = self.m_listNode:getChildren()
        if (#cellVec > 0) then
            for i = 1, #cellVec do
                local cell = cellVec[i]
                if (cell and cell:isTouchInNode(x, y, self.m_touchPoint)) then
                    cell:onTouchBegan(x, y)
                    return true
                end
            end
        end
    end

    return false
end

function AchievementTaskTitleCell:onTouchMoved(x, y)
end

function AchievementTaskTitleCell:onTouchEnded(x, y)
    local mv = y - self.m_touchPoint.y
    if (math.abs(mv) > 20) then
        return
    end

    local cellVec = self.m_listNode:getChildren()
    if (#cellVec) then
        for i = 1, #cellVec do
            local cell = cellVec[i]
            if (cell and cell:isTouchInNode(x, y)) then
                cell:onTouchEnded(x, y)
                return
            end
        end
    end

    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if (self.m_type == 0) then
        self.m_type = 1
        classOpenVec[self.m_idx] = self.m_type
        self:onClickOpen(90)
        CCSafeNotificationCenter:postNotification(KNIGHT_LIST_VIEW_UP)
    else
        self.m_type = 0
        classOpenVec[self.m_idx] = self.m_type
        self:onClickOpen(0)
        CCSafeNotificationCenter:postNotification(KNIGHT_LIST_VIEW_UP)
    end
end

function AchievementTaskTitleCell:onClickOpen(ration)
    if (CCCommonUtilsForLua:call("isFlip")) then
        ration = ration * (-1)
    end
    local rotateto = cc.RotateTo:create(0.2, ration)
    self.m_jiantouSpr:runAction(rotateto)
end

------------------------AchievementTaskCell-----------------------------
function AchievementTaskCell:ctor(idx)
    utils.getExtendClass( "Template_ui" ):create(self,"AchievementTaskCell.ccbi",0,nil,true,{
        "onClickBtnGo","onGetButtonClick"
    })

    self.control = require("game.WelfareIntegrate.AchievementTask2026.AchievementTaskController").getInstance()
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_btnGo, getLang("53142945"))
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_getButton, getLang("53142946"))
end

function AchievementTaskCell:refreshCell(data , idx)
    self.m_data = data
    local taskCfg = self.control:getTaskCfgById(data.taskId)
    if taskCfg == nil then
        return
    end
    self.taskId = data.taskId
    -- 文本信息
    local text = ""
    local descArr = string.split(taskCfg.task_name_para, ",")
    if #descArr == 1 then
        text = getLang(taskCfg.task_name,descArr[1])
    elseif #descArr == 2 then
        text = getLang(taskCfg.task_name,descArr[1],descArr[2])
    end
    self.ui.m_lbDesc:setString(text)

    local targetNum = atoi(taskCfg.task_num)
    local curNum = atoi(data.process)
    local showNum = math.min(curNum, targetNum) -- 完成值显示，不能大于当前目标的最大值
    local lbWidth = self.ui.m_lbDesc:getContentSize().width
    local curPosX = self.ui.m_lbDesc:getPositionX() + lbWidth + 5
    self.ui.m_lbCurNum:setPositionX(curPosX)
    self.ui.m_lbCurNum:setString(showNum)
    self.ui.m_lbTargetNum:setString("/"..targetNum)
    local targetPosX = self.ui.m_lbCurNum:getContentSize().width + curPosX
    self.ui.m_lbTargetNum:setPositionX(targetPosX)
    local color = showNum >= targetNum and cc.c3b(251, 235, 187) or cc.c3b(199, 54, 41)
    self.ui.m_lbCurNum:setColor(color)

    -- 设置按钮状态 任务状态（0:未完成, 1:完成未领取, 2:已完成）
    self.ui.m_getButton:setVisible(false)
    self.ui.m_btnGo:setVisible(false)
    self.ui.m_isDoneImg:setVisible(false)
    self.ui.m_layerBtn:setVisible(true) -- 避免道具弹窗误触
    if data.state == '0' then
        self.ui.m_btnGo:setVisible(true)
    elseif data.state == '1' then
        self.ui.m_getButton:setVisible(true)
    elseif data.state == '2' then
        self.ui.m_isDoneImg:setVisible(true)
        self.ui.m_layerBtn:setVisible(false)
    end

    self.ui.m_getButton:setEnabled(true)
    --奖励物品
    self.rewardId = taskCfg.reward
    self:checkRewardId()

    -- 跳转信息
    self.gotoType = taskCfg.gotype
    self.gotoId = taskCfg.go
    
end

function AchievementTaskCell:checkRewardId()
    local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
    if reward == nil then
        GlobalData:call("requestRewardData", self.rewardId)
        local function onGetRewardDetailBack(ref)
            local rewardId = ""
            if ref then rewardId = ref:getCString() end
            if self.rewardId and self.rewardId == rewardId then
                CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
                local reward = GlobalData:call("getCachedRewardData", tostring(self.rewardId))
                local rwdData = arrayToLuaTable(reward)
                self:refreshRewardView(rwdData)
            end
        end
        local handler = self:registerHandler(onGetRewardDetailBack)
        CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_REWARD_DETAIL_BACK")
	else
        local rwdData = arrayToLuaTable(reward)
        self:refreshRewardView(rwdData)
    end
end

function AchievementTaskCell:refreshRewardView(rwdData)
    self.m_rewards = {}
    for k, v in pairs(rwdData) do
        self.m_rewards[#self.m_rewards + 1] = v
    end	
    self.ui.m_iconNode:removeAllChildren()
    local tn = utils.getMultiRewardNode(self.m_rewards,{350,"icon_kuang.png",
    68,80,0.9,{cc.c3b(255, 255, 255),16},0})
    self.ui.m_iconNode:addChild(tn)
end

function AchievementTaskCell:isTouchInNode(x, y, touchPoint)
	if touchPoint then 
		self.m_touchPoint = touchPoint 
	end
end

-- 任务跳转
function AchievementTaskCell:onClickBtnGo()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    if  self.gotoId == "" or  self.gotoId == nil then
        tid ="0"
    end
    PopupViewController:call("removeAllPopupView")
    CCCommonUtilsForLua.jumpToTarget(self.gotoType,self.gotoId)
end

function AchievementTaskCell:onGetButtonClick()
    SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
    self.ui.m_getButton:setEnabled(false)
    self.control:reqGetAward(self.taskId)
end
return AchievementTaskView
