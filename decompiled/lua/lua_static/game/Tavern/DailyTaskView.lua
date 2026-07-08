-- local view
local ind = 0
local DailyTaskView = class("DailyTaskView", 
	function() 
		return CCNode:create() 
	end
)
DailyTaskView.__index = DailyTaskView

function DailyTaskView:create()
	local view = DailyTaskView.new()
	-- package.loaded["game.Tavern.DailyTaskView_ui"] = nil
	Drequire("game.Tavern.DailyTaskView_ui"):create(view,1)
	if view:initView() == true then
		return view
	end
end

function DailyTaskView:getView()
	if isOpen then return self end
end

function DailyTaskView:initView()
	local cmd = require("game.command.OpenDailyTaskCommand").create(2)
	cmd:send()

	if CCLoadSprite:call("loadDynamicResourceByName", "dailyTask") == false then
		-- E100091=领主大人，资源下载中，请稍后尝试操作。
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("E100091"))
		MyPrint("DailyTaskView:initView error return false",getLang("E100091"))
		return false
	end
    ind = ind + 1
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	-- self:refreshView()
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			--self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end

	MyPrint("DailyTaskView:initView registerScriptTouchHandler")
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	local rewardId = DailyTaskController.getInstance():getTodayBoxRewardId(DailyTaskController.getInstance().boxId)
	self.boxId = tostring(rewardId)
	GlobalData:call("checkAndRequestRewardData", self.boxId)
	local rwd = GlobalData:call("getCachedRewardData", self.boxId)
	if nil == rwd then
		return true
	end
	return true
end

function DailyTaskView:getRewardBack(ref)
	local index = ref:getCString()
	local rwid = self:getRewardIdByIndex(tonumber(index))
	local rwdData = GlobalData:call("getCachedRewardData", rwid)
	PortActController:call("flyReward", rwdData, true)
   	RewardController:call("retReward", rwdData)
   	self:resetBoxReward()
end

function DailyTaskView:onEnter() 
	if self.m_data then
		self:refreshView()
	end
    self.tickSchedule = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onGameTick() end, 1, false)
    -- self:setTitleName(getLang("167543"))
	self.ui.m_tileLabel:setString(_lang("167547"))
	self.ui.m_recommendLabel:setString(_lang("167545")) 
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_goButton, _lang("167546"))
	CCCommonUtilsForLua:setButtonTitle(self.ui.m_award_01Button, _lang("167548"))
	-- CCCommonUtilsForLua:setButtonTitle(self.ui.m_award_00Button, _lang("167548"))

	local function onGetRwdDetailBack( ref )
        self:getRewardBack(ref)    
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_BOX_REWARD_BACK")

    local function onRefreshBack( ref )

        self:refreshView()    
    end
    local handler2 = self:registerHandler(onRefreshBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_GET_REWARD_BACK")
	local function onGetRwdDetailBack( ref )
        self:getRewardDetailBack(ref)    
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")

    local function onOpenTask( ref )
    	MyPrint("onOpenTask" )
    	self:refreshView()
    end
    local handler2 = self:registerHandler(onOpenTask)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_OPEN_DAILY_TASK")
end

function DailyTaskView:onExit()
	if self.tickSchedule then cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.tickSchedule) end
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_OPEN_DAILY_TASK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_BOX_REWARD_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_DETAIL_BACK")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_REWARD_BACK")
end

function DailyTaskView:onCleanup()
end

function DailyTaskView:registerScriptObserver()
end

function DailyTaskView:onAward_00ButtonClick()
	DailyTaskController:getReward(DailyTaskController.getInstance().boxId,true,false)
	dialog = getLang("167551")
	local dialogs = {dialog}
	local view = LuaNpcTalkView.create(dialogs, nt)
	if view ~= nil then
		PopupViewController:call("addPopupView", view)
	end
	self:haveFinish()
end

function DailyTaskView:onAward_01ButtonClick()
	DailyTaskController:getReward(tostring(self.superTask.id),false,true)
	self:refreshView()
end

function DailyTaskView:onCloseClick()
end

function DailyTaskView:onGoButtonClick()
	PopupViewController:call("removeAllPopupView")
	DailyTaskController.getInstance():goActTarget(tostring(self.superTask.id))
end

function DailyTaskView:onHelpButtonClick()
	PopupViewController:call("getInstance"):call("addPopupInView", Drequire("game.Tavern.DailyTaskInfoView"):create(self.superTask))
end

function DailyTaskView:refreshView( obj )
	local keys = DailyTaskController.getInstance():getCurTaskKeyList()
	self.m_haveFinish = 0
	self.m_maxTask = 0
	self.m_data = {}
	self.superTask = nil
	self.taskNumber = keys:count()
	local haveFinish = 0
	for i = 0, keys:count() - 1 do
	    local d = DailyTaskController.getInstance():getDailyTaskInfo(keys:objectAtIndex(i):getCString())
		if tonumber(d.type) == 1 then
			if tonumber(d.state) ~= 2 then
				self.superTask = d
			end
			self.taskNumber = keys:count() - 1
		else
			if tonumber(d.state) == 2 then
				haveFinish = haveFinish + 1
			else
				self.m_data[#self.m_data +1] = {dailyTaskData = d, rootView = self}
			end
		end
	end
	self.ui.m_noneLabel:setVisible(false)
	if (self.superTask ~= nil) then--根据有没有超值任务判断TabViewNode
		self.ui.m_List_01Node:setVisible(false)
		self.ui.m_List_00Node:setVisible(true)
		self.ui.m_recommendNode:setVisible(true)
		self.ui:setTableViewDataSource("m_List_00TableView", self.m_data)
		self.ui.m_tileLabel1:setString(_lang("167544"))
		self.ui.m_nameLabel:setString(_lang(self.superTask.taskName))
		self.ui.m_detailLabel:setString(_lang_1(self.superTask.description,self.superTask.maxPhase))
		self.ui.m_progress_01Label:setString(self.superTask.currPhase .. "/" .. self.superTask.maxPhase)
		self.ui.m_progress_01Sprite:setContentSize(CCSizeMake(276 * self.superTask.currPhase / self.superTask.maxPhase,20)) 
		local img = CCLoadSprite:call("createSprite",self.superTask.icon .. ".png") 
		self.ui.m_pictureNode:addChild(img)
		if tonumber(self.superTask.state) == 0 then
			self.ui.m_award_01Button:setVisible(false)
			self.ui.m_goButton:setVisible(true)
		else
			self.ui.m_award_01Button:setVisible(true)
			self.ui.m_goButton:setVisible(false)
		end
	else
		self.ui.m_List_01Node:setVisible(true)
		self.ui.m_List_00Node:setVisible(false)
		self.ui.m_recommendNode:setVisible(false)
		self.ui:setTableViewDataSource("m_List_01TableView", self.m_data)
		self.ui.m_tileLabel1:setString(_lang("167547"))
	end

	if #self.m_data == 0 then
		-- self.ui.m_award_00Button:setVisible(true)
		-- self.ui.m_progress_00Sprite:setVisible(false)
		if DailyTaskController.getInstance().boxState == 1 then
			self:haveFinish()
		end
	else
		self.m_haveFinish = haveFinish
		self.m_maxTask = keys:count()
	end
	MyPrint("before getReward  detail")
	
	self:resetBoxReward()
	self:sendGetRewardDetail()
	MyPrint("end getReward  detail")
	self.ui.m_pNumLabel:setString(DailyTaskController.getInstance():getTaskNumCompleted())
end

function DailyTaskView:onTouchBegan( x, y )
	return true	
end

function DailyTaskView:onTouchEnded( x, y )
	if (isTouchInside(self.ui.m_boxSprite, x, y)) then
		self:boxDetail()
	end
end

function DailyTaskView:onGameTick(dt)
	local timeStamp = GlobalData:call("getTimeStamp")
	local tomorrow_time = GlobalData:call("shared"):getProperty("tomorrow_time")
	local lastTime = tomorrow_time - timeStamp + 300
	-- if lastTime > 0 then
	-- 	self.ui.m_timeLabel:setString(getLang("133106", CC_SECTOA(lastTime)))
	-- else
	-- 	self.ui.m_timeLabel:setString("")
	-- end
end

function DailyTaskView:boxDetail( )
	if (self.m_waitInterfaceStage ~= nil) then
		self.m_waitInterfaceStage:call("remove")
		self.m_waitInterfaceStage = nil
	end
	local curNum = self.m_haveFinish
	local endNum = self.taskNumber
	local view = Drequire("game.quest.QuestRewardInfoView"):create(self.rd)
	if (curNum < endNum) then
		view:setCallback(nil, getLang("confirm"), getLang("2000291", tostring(endNum - curNum)))
	else
		local function callback()
			self:onAward_00ButtonClick()
		end
		view:setCallback(callback, getLang("107516"), getLang("133251"))
	end
	PopupViewController:call("addPopupView", view)
end

function DailyTaskView:resetBoxReward(  )
	local xmlData = CCCommonUtilsForLua:getGroupByKey("daily_task_reward")
	if xmlData == nil then 
		return 
	end
	self.m_activeIndex = 1
	self.m_xmlData = xmlData
	local function sort( data1,data2 )
		return tonumber(data1.point) < tonumber(data2.point)
	end
	table.sort( xmlData, sort )
	self.keys = {"170510","170511","170512","170513"}
	self.maxPoint = 0
	local nowPoint = DailyTaskController.getInstance():getTaskNumCompleted()
	local bowGetedIndex = DailyTaskController.getInstance():getBoxRewardIndex()
	local index = 1
	local scaleIndex = 1
	local w = 486
	local scalew = 1
	local tmp_point = 0
	local init_progress_ok = false
	--进度条不成比例 计算规则
	for k= 1 ,#self.keys do 
		local key = self.keys[k]
		local v = xmlData[key]
		self:setBoxActive(index,false)

		self:setBoxScoreLabel(index,v.point)
		if tonumber(nowPoint) >= tonumber(v.point) then 
			--标记进度
			scalew = index * 486/4
			tmp_point = v.point
			if tonumber(bowGetedIndex) >= tonumber(tmp_point) then 
				self.m_activeIndex = index+1--当前已领取，下一个是可领取状态
				self:setBoxActive(index,true)
				self:setBoxOpen(index)
			elseif tonumber(bowGetedIndex) == tonumber(tmp_point) then
		
			elseif tonumber(bowGetedIndex) == 0 then 
				self.m_activeIndex = 1
			end
		else
			self:setBoxActive(index,false)
			--计算分界点之后的进度条
			if init_progress_ok == false then 
				local d = tonumber(v.point) - tonumber(tmp_point)
				local now_d = tonumber(nowPoint) - tonumber(tmp_point)
				if now_d < 0 then 
					now_d = 0
				end
				scalew = scalew + now_d/d * 486/4
				init_progress_ok = true
			end
		end
		index = index + 1
		self.maxPoint  = v.point
	end
	local scale = scalew/486
	if scale > 1 then 
		scale = 1
	end
	MyPrint("now scale ",scale,"and scalew is ",scalew,"active index is ",self.m_activeIndex,"bowGetedIndex ",bowGetedIndex)
	self.ui.m_progress:setScaleX(scale)
	local lblposx = scale * 530 - 15
	self.ui.m_pNumLabel:setPositionX(lblposx)
	self.ui.m_pNumLabel:setAnchorPoint(cc.p(1,0.5))
	if self.m_activeIndex <= 4 and tonumber(xmlData[self.keys[self.m_activeIndex]].point) <=  tonumber(nowPoint) then 
		self:setBoxActive(self.m_activeIndex,true)
	end
end

function DailyTaskView:sendGetRewardDetail()
	MyPrint("sendGetRewardDetail")
	local rewardlist = {}
	for k = 1, 4 do 
		local rwid =  self:getRewardIdByIndex(k)

		dump(rwid,"sendGetRewardDetail rwid")

		rewardlist[k] = rwid
	end
	self.rewardDict = {}
	for k,v in pairs(rewardlist) do 
		local reward_id = tostring(v)

		local rwd = GlobalData:call("getCachedRewardData", reward_id)
		self.rwdData = arrayToLuaTable(rwd)
		if #self.rwdData == 0 then 
			GlobalData:call("checkAndRequestRewardData", reward_id)
		else
			self:getRewardDetailBack(CCString:create(reward_id))
		end
	end
end

function DailyTaskView:getRewardDetailBack(ref)
	local rwdId = ref:getCString()
	if rwdId == "" then
		MyPrint("reward id is lost ")
		return 
	end
	local rwd = GlobalData:call("getCachedRewardData", rwdId)
	local m_rwdData = arrayToLuaTable(rwd)
	self.rewardDict[rwdId] =  m_rwdData
end

function DailyTaskView:showRewardInfo( rewardid)
	local detailData = self.rewardDict[rewardid] 
	dump(detailData,"detailData")
	if detailData ~= nil and #detailData > 0 then 
		myRequire("game.CommonPopup.RewardShowView")
		local view = RewardShowView.create(detailData, getLang("102139"))
		PopupViewController:call("addPopupView", view)
	end
end

function DailyTaskView:getRewardIdByIndex( index)
	if self.m_xmlData == nil or self.keys == nil or index > #self.keys then
		return ""
	end 
	local key = self.keys[index]
	local tmpdata = self.m_xmlData[key].reward
	local level_reward  = string.split(tmpdata,"|")
	local mainCityLv = FunBuildController:call("getMainCityLv")
	local default = ""
	for k,v in pairs(level_reward) do 
		local level_str = level_reward[k]
		local level2rid = string.split(level_str,";")

		if #level2rid == 2  and tostring(mainCityLv) == level2rid[1] then 
			return level2rid[2]
		end
		if #level2rid == 2 then 
			default = level2rid[2]
		end
	end
	return default
end

function DailyTaskView:isCanSendReward( index )
	
	
	if self.m_activeIndex == index then 
		local nowPoint = DailyTaskController.getInstance():getTaskNumCompleted()
		local xmlData = CCCommonUtilsForLua:getGroupByKey("daily_task_reward")
		if  tonumber(xmlData[self.keys[self.m_activeIndex]].point) <=  tonumber(nowPoint) then 
			return true 
		end
	end

	return false
end

function DailyTaskView:clickIndex( index )
	local rwid = self:getRewardIdByIndex(index)
	if self:isCanSendReward(index) then 
		self:setBoxOpen(index)
   		DailyTaskController:getReward(tostring(self.m_data.id),true,index)
	else
		self:showRewardInfo(rwid)
	end
end

function DailyTaskView:m_boxButton1Click()
	self:clickIndex(1)
end

function DailyTaskView:m_boxButton2Click()
	self:clickIndex(2)
end
function DailyTaskView:m_boxButton3Click()
	self:clickIndex(3)
end
function DailyTaskView:m_boxButton4Click()
	self:clickIndex(4)
end
function DailyTaskView:setBoxOpen( index )
	local btnOpen = self.ui["m_boxOpenSprite" ..tostring( index ) ]
	local btnNormal = self.ui["m_rewardSp" ..tostring( index) ]
	btnOpen:setVisible( true )
	btnNormal:setVisible( false)
end
function DailyTaskView:setBoxScoreLabel(index,score)
	local boxScorelbl = self.ui["m_numLabel" ..tostring( index ) ]
	if score ~= nil and boxScorelbl ~= nil then 
		boxScorelbl:setString(score)
	end
end

function DailyTaskView:setBoxActive(index ,active )

	local btnOpen = self.ui["m_boxOpenSprite" ..tostring( index ) ]
	local btnNormal = self.ui["m_rewardSp" ..tostring( index) ]
	 CCCommonUtilsForLua:call("setSpriteGray", btnNormal, not active)
end

function DailyTaskView:haveFinish()
	CCCommonUtilsForLua:call("setSpriteGray", self.ui.m_boxSprite, true)
	self.ui.m_award_00Button:setEnabled(false)
	self.ui.m_noneLabel:setVisible(true)
	self.ui.m_noneLabel:setString(_lang("167551"))
end

return DailyTaskView