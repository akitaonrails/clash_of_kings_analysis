
local NewAllianceBossSummon = class("NewAllianceBossSummon", PopupBaseView)

local NewAllianceBossSummonBtnCell = class("NewAllianceBossSummonBtnCell", function()
	return cc.Layer:create()
end)

local LEVEL_MAX_COUNT = 6 --等级数量 最多5个等级
function NewAllianceBossSummonBtnCell:create(data,idx,fun)
	local node = NewAllianceBossSummonBtnCell.new()
	if (node:initNode(data,idx,fun)) then
		return node
    end
    return nil
end

function NewAllianceBossSummonBtnCell:initNode(data,idx,fun)

    local ret = true;
    -- local proxy = cc.CCBProxy:create()
    -- self.node = CCBReaderLoad("NewAllianceBossSummonBtnCell.ccbi", proxy, self)
    -- self:addChild(self.node)
   -- self:setContentSize(CCSize(187.2, 60.8))    
    self.m_idx = idx
	self.m_fun = fun
  	local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)

	local iconSpr = CCLoadSprite:call("createScale9Sprite","Common666_butten_lan2.png")
	CCCommonUtilsForLua:call('setSpriteMaxSize', iconSpr, CCSize(187.2, 40), true)
	iconSpr:setAnchorPoint(cc.p(0,1))
	iconSpr:setScaleY(0.8)
	self:addChild(iconSpr)
    self.m_spr = iconSpr
  
	
	
	local itemNum = cc.Label:create()
	self:addChild(itemNum)
	itemNum:setSystemFontSize(18)

	itemNum:setString(data)
	itemNum:setAnchorPoint(0.5, 0.5)
	itemNum:setPosition(cc.p(70,-30))
	self.m_name = itemNum
    return ret
end

function NewAllianceBossSummonBtnCell:changeSprite(index)
	if self.m_idx == index then
		self.m_name:setColor(cc.c3b(251,235,187))
		self.m_spr:setSpriteFrame(CCLoadSprite:call("loadResource", "Common666_butten_cheng2.png"))
	else
		self.m_name:setColor(cc.c3b(190,192,195))
		self.m_spr:setSpriteFrame(CCLoadSprite:call("loadResource", "Common666_butten_lan2.png"))
	end
end


function NewAllianceBossSummonBtnCell:onEnter()
    
end

function NewAllianceBossSummonBtnCell:onExit()
    
end

function NewAllianceBossSummonBtnCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    if isTouchInsideVis( self.m_spr, x, y) then
        return true
    end
    return false
end

function NewAllianceBossSummonBtnCell:onTouchMoved(x, y)
end

function NewAllianceBossSummonBtnCell:onTouchEnded(x, y)
    if isTouchInsideVis( self.m_spr, x, y)  then
        if self.m_fun then
			self.m_fun(self.m_idx)
		end
    end
end


function NewAllianceBossSummon:create(data)
	local view = NewAllianceBossSummon.new()
	
	Drequire("game.allianceBossNew.NewAllianceBossSummonView_ui"):create(view, 1)
	
    view:initView(data)
	return view
end

function NewAllianceBossSummon:initView(data)
	self.ui.m_titleLabel:setString(getLang("52793240")..getLang("52793237")..data.index)

	self.m_data = data
	self.touchLayer = cc.Layer:create()
    self:addChild(self.touchLayer)

    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
            self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
	Drequire('game.allianceBossNew.NewAllianceBossController')
	self.ctl = NewAllianceBossController.getInstance()

	local scrollView = cc.ScrollView:create()
    scrollView:setViewSize(self.ui.m_listNode:getContentSize())
    scrollView:setPosition(CCPoint(0,0))
    scrollView:setScale(1.0)
    scrollView:ignoreAnchorPointForPosition(true)
    scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    scrollView:setClippingToBounds(true)
    scrollView:setBounceable(true)
    scrollView:setTouchEnabled(true)
    self.m_scrollView = scrollView
    self.ui.m_listNode:addChild(scrollView)

	self.isManually_open = false -- 手动开启
	self.m_selectIndex = 0
	self.m_pos = {-258,-87,87}
	

	self.m_selectData = {}
	local curTime = getTimeStamp()   
	local formatTime = os.date("*t", curTime)
	
	-- 按 5 分钟向上取整（跨小时/跨天/跨月自动处理）
	-- 例如：4/30 23:58 -> 5/1 00:00
	local roundedTs = math.floor((curTime + 299) / 300) * 300
	local roundedTime = os.date("*t", roundedTs)
	table.insert(self.m_selectData,roundedTime.month.."/"..roundedTime.day)
	table.insert(self.m_selectData,roundedTime.hour)
	table.insert(self.m_selectData,roundedTime.min)

	self.m_oldData = {}
	for key, v in pairs(self.m_selectData) do
		table.insert(self.m_oldData,v)
	end
	
	self:onSendCmd()

    return true
end

function NewAllianceBossSummon:refreshView()
	local state = self.m_state
	self.ui.m_rightBtn:setVisible(not self.isManually_open)
	self.ui.m_leftBtn:setVisible( self.isManually_open)
	
	self.ui.m_bottomNode:setVisible(not self.isManually_open )
	self.ui.m_pLabelTTF66:setVisible(not self.isManually_open)
	self.ui.m_goToBtn:setVisible(false)
	if self.isManually_open then
		self.ui.m_selectDetailLab:setString(getLang("52793249"))

	else
		self.ui.m_selectDetailLab:setString(getLang("52793250"))
		
	end
	
	if state == 0 then--可召唤
		self.ui.m_stateDesLab:setString(getLang("52793257"))
	elseif state == 1 then--已经召唤
		self.ui.m_stateDesLab:setString(getLang("52793258"))
		self.ui.m_stateDesLab:setVisible(true)
	elseif state == 2 then--cd中
		self.hasInit = true
		--self.ui.m_stateDesLab:setString(getLang("52CD82AB"))
		self.ui.m_stateDesLab:setVisible(true)
	
	end

	self.ui.m_stateDesLab:setVisible(self.isManually_open)
	self.ui.m_summonBtn:setEnabled(false)
	self.ui.m_summonBtn:setVisible(false)
	self.ui.m_appointmentBtn:setVisible(not self.isManually_open)
	if state == 0   then
		if self.isManually_open then
			self.ui.m_summonBtn:setVisible(true)
			self.ui.m_summonBtn:setEnabled(true)
			CCCommonUtilsForLua:setButtonTitle(self.ui.m_summonBtn, getLang("52793240"))
		-- 自动阶段的可召唤状态
		else
			--self.ui.m_appointmentBtn:setVisible(true)
			
		end
		
	end

	if tonumber(self.scheduleTime) == 0 then
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_appointmentBtn, getLang("52793260"))
	else
		local name = self:getIsCancle() == true and "52793263" or "52793261"
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_appointmentBtn, getLang(name))
		--CCCommonUtilsForLua:setButtonTitle(self.ui.m_appointmentBtn, getLang("52793261"))
	end
	
	if state == 2 and self.isManually_open  then
		self.ui.m_summonBtn:setVisible(true)
		self.ui.m_summonBtn:setEnabled(false)
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_summonBtn, getLang("52793240"))
	end

	if self.isManually_open then
		
	end

	if state == 1 then
		self.ui.m_goToBtn:setVisible(true)
	end
end

function NewAllianceBossSummon:onCellCallBack(idx)
	
	
	for i = 1, # self.btnArr, 1 do
		 self.btnArr[i]:changeSprite(idx)
	end
	
	if tonumber(self.scheduleTime) ~= 0 then
		local name = self:getIsCancle() == true and "52793263" or "52793261"
		CCCommonUtilsForLua:setButtonTitle(self.ui.m_appointmentBtn, getLang(name))

	end
	local data = self.m_dataArr[self.m_selectIndex]

	local c_d = string.split(self.m_oldData[1],"/")
	-- 天只应来自“日期列”，不能用当前列索引（当前列可能是小时/分钟）
	local dayStr = self.m_selectData[1]
	if self.m_selectIndex == 1 then
		dayStr = data[idx]
	end
	local day = string.split(dayStr, "/")
	if self.m_selectIndex == 1 then
	
		local hourA = {}
		if tonumber(day[1]) > tonumber(c_d[1]) or tonumber(day[2]) > tonumber(c_d[2]) then
			for i = 1, 23, 1 do
				table.insert(hourA,i)
			end
		else
			for i = 1, 23, 1 do
				if i >= tonumber(self.m_oldData[2]) then
					table.insert(hourA,i)
				end
			end
		end 
		self.m_dataArr[2] = hourA
	elseif self.m_selectIndex == 2 then
		day = string.split(self.m_selectData[1],"/")
	end
	local hour = self.m_oldData[2]
	self.m_selectData[self.m_selectIndex] = data[idx]
	self:refreshDate()

	

	local minuteA = {}
	if tonumber(day[1]) > tonumber(c_d[1]) or tonumber(day[2]) > tonumber(c_d[2]) or self.m_selectData[2] > hour then
		for i = 1, 12, 1 do
			table.insert(minuteA,(i-1)*5)
		end
	else
		for i = 1, 12, 1 do
			if (i-1)*5 >= self.m_oldData[3]  then
				table.insert(minuteA,(i-1)*5)
			end
		end
	end

	
	self.m_dataArr[3] = minuteA
end

function NewAllianceBossSummon:getIsCancle()
	local cancle = false
	if tonumber(self.scheduleTime) ~= 0 then
		--local utc_date = os.date("%Y-%m-%d %H:%M:%S", tonumber(self.scheduleTime)/1000) 
		local formatTime = os.date("*t", tonumber(self.scheduleTime)/1000)
		local arr = string.split(self.m_selectData[1],"/")
		local m = tonumber(arr[1])
		local d = tonumber(arr[2]) 
		local h = tonumber(self.m_selectData[2])
		local mi = tonumber(self.m_selectData[3])
		if formatTime.month == m and formatTime.day == d and formatTime.hour == h and formatTime.min == mi then
			cancle = true
		end
	end 
	return cancle
end

function NewAllianceBossSummon:refreshDataList(tag)
  
	self.m_scrollView:getContainer():removeAllChildren()
    self.btnArr = {}
    local function fun( idx )
        self:onCellCallBack(idx)
		self.ui["m_dateSelectBtn"..self.m_selectIndex]:setScaleY(1)
		self.m_selectIndex = 0
		self.ui.m_menumNode:setVisible(false)
    end

    local data = self.m_dataArr[tag]
    for k, v in pairs(data) do
		local d = v
		local s_d = self.m_selectData[tag]
		if tag == 1 then
			local tbl = string.split(v,"/")
			d = tbl[2]
			tbl = string.split(s_d,"/")
			s_d = tbl[2]
		end
        local btn = NewAllianceBossSummonBtnCell:create(d,k,fun)
        btn:setAnchorPoint(cc.p(0,1))
        btn:setPositionY((#data - k + 1) * 64)
		
		local i = tonumber(d) == tonumber(s_d) and k or 0

        btn:changeSprite(i)
        self.m_scrollView:addChild(btn)
        self.btnArr[k] = btn
    end
    
    self.m_scrollView:setContentSize(CCSize(self.ui.m_listNode:getContentSize().width,#data * 64))
    self.m_scrollView:setContentOffset(cc.p(0,self.ui.m_listNode:getContentSize().height - #data * 64))
end

function NewAllianceBossSummon:onSendCmd()
	self.ctl:getCmdManager():reqSummonMain(self.m_data.id)

end

function NewAllianceBossSummon:createTableView()
	self.m_tableView = cc.TableView:create(self.ui.m_listNode:getContentSize())
	self.m_tableView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
	self.m_tableView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
	self.m_tableView:setDelegate()

	local function scrollViewDidScroll( view )
		return self:scrollViewDidScroll(view)
	end

	self.m_tableView:registerScriptHandler(scrollViewDidScroll,cc.SCROLLVIEW_SCRIPT_SCROLL)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:cellSizeForTable(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
	self.m_tableView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
	self.m_tableView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
	self.ui.m_listNode:addChild(self.m_tableView)
    self.m_tableView:reloadData()
end


function NewAllianceBossSummon:onDateSelectClick(pSender, event)
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	local tag = pSender:getTag()
	if tag == self.m_selectIndex then
		self.m_selectIndex = 0
		self.ui.m_menumNode:setVisible(false)
		self.ui["m_dateSelectBtn"..tag]:setScaleY(1)
		return
	end
	self.m_selectIndex = tag
	self.ui.m_menumNode:setPositionX(self.m_pos[tag])
	self.ui.m_menumNode:setVisible(true)

	for i = 1, 3, 1 do
		self.ui["m_dateSelectBtn"..i]:setScaleY( i == tag and -1 or 1)
	end

	self:refreshDataList(tag)
end


function NewAllianceBossSummon:onCloseButtonClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self:closeSelf()
end
-- 预约
function NewAllianceBossSummon:onAppointmentClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	--
	if not  self.ctl:isAllianceLeader() then
		CCCommonUtilsForLua:call("flyHint", "", "", getLang("52793278"))
		return
	end
	
	if self:getIsCancle() == true then
		self.ctl:getCmdManager():reqReserve(self.m_data.id,0)
	else
		
		local date_arr = string.split(self.m_selectData[1],"/") 
		local curTime = getTimeStamp()   
		--local utc_date = os.date("%Y-%m-%d %H:%M:%S", curTime) 
		
		local formatTime = os.date("*t", curTime)
		local date_table = {
			year = tonumber(formatTime.year),
			month = tonumber(date_arr[1]),
			day = tonumber(date_arr[2]),
			hour = tonumber(self.m_selectData[2]),
			min = tonumber(self.m_selectData[3]),
			sec = tonumber(0)
		}

		local timestamp = os.time(date_table)

		if timestamp < curTime then
			CCCommonUtilsForLua:call("flyHint", "", "", "请调整到大于当前的时间")
			return
		end
		self.ctl:getCmdManager():reqReserve(self.m_data.id,timestamp)
	end
end
-- 召唤
function NewAllianceBossSummon:onSummonClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)

	if self.ctl:isAllianceLeader() then
		self.ctl:getCmdManager():reqSummon(self.m_data.id)
	else
		local config = self.ctl:territoryConfigByIndex(tonumber(self.m_data.index))
		local function fun(  )
		local boss_config = self.ctl:getBossConfigById(tostring(config.boss_id))

		local desc = getLang("52793279", getLang(config.name),getLang(boss_config.boss_name))
			ChatController:call("sendCountryOldChatFromStandalone", 1, 0, desc, "", "", "") -- 发送到联盟频道
			-- 4249724=求助成功，在联盟聊天中查看
			CCCommonUtilsForLua:call("flyHint", "", "", getLang("4249724"))
		end
		YesNoDialog:call("show", getLang("2910554"), cc.CallFunc:create(fun))
	end
	
end

function NewAllianceBossSummon:onEnter()
	gNotifierCenter:listen("allianceNewBoss.scheduleInfo", self.onGetData, self)
	gNotifierCenter:listen("allianceNewBoss.summon", self.onSummonData, self)
	gNotifierCenter:listen("allianceNewBoss.schedule", self.onReserveData, self)
	--gNotifierCenter:listen("get_next_data", self.onSendCmd, self)
	self.hasInit = false
	self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
        if not tolua.isnull(self) then
            self:update(dt) 
        end
    end, 1, false)
end

function NewAllianceBossSummon:onExit()
	gNotifierCenter:ignore("allianceNewBoss.scheduleInfo", self.onGetData, self)
	gNotifierCenter:ignore("allianceNewBoss.summon", self.onSummonData, self)
	gNotifierCenter:ignore("allianceNewBoss.schedule", self.onReserveData, self)
	 unscheduleUpdate(self)
end

function NewAllianceBossSummon:update()
    
    local curTime = getTimeStamp()  
    
    if self.m_endTime == nil or self.hasInit == false then
        return
    end
   
    local time = math.floor(self.m_endTime - curTime)
	self.ui.m_stateDesLab:setString(getLang("52793259",format_time(time)))
	if self.m_endTime - curTime < 0 then
		self.m_endTime = nil
		self:onSendCmd()
	end
end

function NewAllianceBossSummon:onGetData(params)
	if table.isNilOrEmpty(params) then
		return
	end
	

	self:setData(params)
	self:refreshView()
	
	self:refreshDate()
end

function NewAllianceBossSummon:setData(params)
	local curTime = getTimeStamp() 
	
	self.scheduleTime = params.scheduleTime
	self.m_state = 0 -- 可召唤
	if tonumber(params.beginTime) ~= 0 and curTime > tonumber(params.beginTime)/1000 
	and tonumber(params.endTime) ~= 0 and curTime < tonumber(params.endTime)/1000 then
		self.m_state = 1-- 已经召唤
	elseif tonumber(params.cdTime) > 0 and curTime < tonumber(params.cdTime)/1000 then
		self.m_state = 2 -- cd 不可召唤
		self.m_endTime = tonumber(params.cdTime)/1000
	end

	if tonumber(self.scheduleTime) ~= 0 and self.m_state == 0 then
		self.m_selectData = {}
		local sec = math.floor(tonumber(self.scheduleTime) / 1000)  
		
		local formatTime = os.date("*t", tonumber(self.scheduleTime) / 1000)
		table.insert(self.m_selectData,formatTime.month.."/"..formatTime.day)
		table.insert(self.m_selectData,formatTime.hour)
		table.insert(self.m_selectData,formatTime.min)

		self.m_oldData = {}
		for key, v in pairs(self.m_selectData) do
			table.insert(self.m_oldData,v)
		end
	end

	local curTime = getTimeStamp()   
	-- if tonumber(self.scheduleTime) ~= 0 then
	-- 	curTime = tonumber(self.scheduleTime)/1000
	-- end
	local formatTime = os.date("*t", curTime)

	self.m_dataArr = {}
	local dayA = {}
	table.insert(dayA,formatTime.month.."/"..formatTime.day)

	local last_day = os.date("*t", os.time({year = formatTime.year, month = formatTime.month + 1, day = 0}))

	for i = 1, 2, 1 do
		local v = formatTime.day + i > last_day.day and 1 or formatTime.day + i
		local m = formatTime.day + i > last_day.day and formatTime.month + 1 or formatTime.month
		if m > 12 then
			m = 1
		end
		table.insert(dayA,m.."/"..v)
	end
	local hourA = {}
	for i = 0, 23, 1 do
		if i >= formatTime.hour then
			table.insert(hourA,i)
	    end
	end
	local minuteA = {}
	if self.m_selectData[2] < formatTime.hour then
	else
		for i = 1, 12, 1 do
			if self.m_selectData[2] == formatTime.hour then
				
				if (i-1)*5 >= formatTime.min  then
					table.insert(minuteA,(i-1)*5)
				end
			else
				table.insert(minuteA,(i-1)*5)
			end
	
		end
	end
	
	--local hourA = {1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24}
	--local minuteA = {5,10,15,20,25,30,35,40,45,50,55}
	table.insert(self.m_dataArr,dayA)
	table.insert(self.m_dataArr,hourA)
	table.insert(self.m_dataArr,minuteA)
end

function NewAllianceBossSummon:refreshDate()
	for i = 1,3,1 do
		self.ui["m_dateLab"..i]:setString(self.m_selectData[i])
	end
	
end

function NewAllianceBossSummon:onSummonData(params)
	self:setData(params)
	self:refreshView()
end

function NewAllianceBossSummon:onReserveData(params)
	self:setData(params)
	self:refreshView()
end

function NewAllianceBossSummon:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_pLayerColor37, x, y) then
        self.touchType = 1
        return true
    end
    return false
end

function NewAllianceBossSummon:onTouchMoved(x, y)

end

function NewAllianceBossSummon:onTouchEnded(x, y)
    if self.touchType == 1 and not touchInside(self.ui.m_pLayerColor37, x, y) then
       self:closeSelf()
    end
end

function NewAllianceBossSummon:onClickRight()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self.isManually_open = true
	self:refreshView()
end

function NewAllianceBossSummon:onClickLeft()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	self.isManually_open = false
	self:refreshView()
end

function NewAllianceBossSummon:onGoToClick()
	SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
	
	local point = WorldController:call("getPointByIndex", tonumber(self.m_data.pointId))
	if SceneController:call("getCurrentSceneId") == 11 then
		WorldMapView:call("gotoTilePoint", point)
	else
		SceneController:call("gotoScene", 11, false, true, tonumber(self.m_data.pointId))
	end
	PopupViewController:call("forceClearAll", true)
end

return NewAllianceBossSummon