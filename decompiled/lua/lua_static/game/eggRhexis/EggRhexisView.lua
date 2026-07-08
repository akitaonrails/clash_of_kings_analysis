require("game.command.EggSmashingCmd")
local EggRhexisView = class("EggRhexisView")

EggRhexisView.__index = EggRhexisView
local EggRhexisView = class("EggRhexisView", 
	function() 
		return PopupBaseView:create() 
	end
)

function EggRhexisView:create()
	local view = EggRhexisView.new()
	require("game.eggRhexis.EggRhexisView_ui"):create(view,1)
	if view:initBase() == true then
		return view
	end
	return  nil 
end

function EggRhexisView:initBase()
	if self:init(true, 0) == false then
    	return false	
	end

	self:setIsHDPanel(true)
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 101, true)
	CCLoadSprite:call("loadDynamicResourceByName", "GoldEgg") 
	self.m_now_egg_index = 0

	self.ui.m_titleTxt:setString(_lang("175400"))
	self.ui.m_refreshLabel:setString(_lang("175402"))
	self.ui.m_rankListButton:setTitleForState(_lang("175406"), cc.CONTROL_STATE_NORMAL)
	self.ui.m_openAllLabel:setString(_lang("175407"))
	self.m_gold = GlobalDataCtr.getPlayerGold()
	return true
end

function EggRhexisView:refreshBoxProgress( now)
	local width = self.ui.m_progress:getContentSize().width - 8

	self.m_score_max = EggController:getInstance():getMaxScore()
	self.m_cur_score = EggController:getInstance():getScore()
	local idx, current_max_score = self:getWidthAndMaxScore()
	MyPrint("m_cur_score,",self.m_cur_score,"idx = ",idx," current_max_score =",current_max_score )
	
	self.m_score_max = current_max_score
	local bg_width = idx * 100 + 100
	-- local bg_width = self.ui.m_progressBg:getContentSize().width - 8
	local box_count  = #self.m_box_data
	if self.m_cur_score == nil then 
		self.m_cur_score = 0 
	end
	if now ~= nil and self.m_cur_score ~= nil then 
		self.m_cur_score = self.m_cur_score  + now
	end
	local base_scale = bg_width/width
	local scale = self.m_cur_score/self.m_score_max
	if scale > 1 then
		scale = 1
	end

	local total_scale = scale * base_scale
	if total_scale < self:getMinScale(idx) then 
		total_scale =  self:getMinScale(idx)
	end
	self.ui.m_progress:setScaleX(total_scale)
	self.ui.m_progressBg:setVisible(true)
	self.ui.m_progress:setVisible(true)
end

function EggRhexisView:getMinScale( index )
	local width = self.ui.m_progress:getContentSize().width - 8
	if index > 0 then 
		return index * 100 /width
	end
	return 0
end

function EggRhexisView:getWidthAndMaxScore(  )
	local idx = 0
	for k,v in pairs(self.m_box_data) do 
		local score = 0
		for value,reward in pairs(v) do 
			score = value
		end
		local current_score = EggController:getInstance():getScore()
		local max_score = EggController:getInstance():getMaxScore()
		if tonumber(current_score )< tonumber(score) then
			return idx,score
		elseif  tonumber(current_score) > tonumber(max_score) then 
			return #self.m_box_data - 1,max_score
		end
		idx = idx+1
	end
end

function EggRhexisView:initRewardBoxView( )
	local width = self.ui.m_progressBg:getContentSize().width - 8
	local list_size = self.ui.m_boxListNode:getContentSize()
	self.m_box_data  = EggController:getInstance():getBoxReward()
	self.ui.m_progress:retain()
	local scale = #self.m_box_data/4

	self.m_scrollView = cc.ScrollView:create()
	self.m_scrollView:setViewSize(CCSizeMake(width, list_size.height))
	self.m_scrollView:setDirection(cc.SCROLLVIEW_DIRECTION_HORIZONTAL)
	self.m_scrollView:setAnchorPoint(ccp(0, 0))
	self.m_scrollView:setDelegate()
	self.m_scrollView:setMaxScale(1.5)
	self.m_scrollView:setContentSize(CCSizeMake(width * scale, list_size.height))
	self.ui.m_boxListNode:addChild(self.m_scrollView)
	self.ui.m_progress:removeFromParent()
	self.m_scrollView:addChild(self.ui.m_progress)
	self.ui.m_progress:setPosition(cc.p(0,28))
	self.ui.m_progress:setVisible(true)	
	self.m_scrollView:setTouchEnabled(true)
	self.ui.m_progress:release()
	self.m_scrollView:setPosition(cc.p(43,0))
	self.m_total_progress_width = width

	local maxscore,reward_count = EggController:getInstance():getMaxScore()
	if reward_count > 5 then 
		self.m_total_progress_width = reward_count/5 * width
	end
	local idx = 0
	local score_rate = self.m_total_progress_width/maxscore
	for k,v in pairs(self.m_box_data) do 
		local cell = require("game.eggRhexis.EggRhexisBoxCell"):create()
		cell:refreshCell(v,idx)
		self.m_scrollView:addChild(cell)
		local score = 0
		for value,reward in pairs(v) do 
			score = value
		end
		local x = idx * 102+43
		cell:setPosition(cc.p(x, 0))
		idx = idx+1
	end
end

function EggRhexisView:initView(data)
	self.m_isInited = true
	self.m_data = data
	self.m_data = {9052001,9052002,9052003,9052004,9052005,9052006}
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			--self:onTouchMoved(x, y)
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
	
	local delegate = {}
	delegate.gridAtIndex = function(tab, idx) return self:gridAtIndex(tab, idx) end
    delegate.numberOfCellsInTableView = function(tab) return self:numberOfCellsInTableView(tab) end
    delegate.numberOfGridsInCell = function(tab) return self:numberOfGridsInCell(tab) end
    delegate.gridSizeForTable = function(tab, idx) return self:gridSizeForTable(tab, idx) end

    local list_size = self.ui.m_listNode:getContentSize()
   	self.m_tabView = require("game.utility.TableViewMultiCol").new(list_size)
    self.m_tabView:setDelegate(delegate)
	self.m_tabView:setDirection(kCCScrollViewDirectionVertical)
	self.m_tabView:setVerticalFillOrder(kCCTableViewFillTopDown)
	self.ui.m_listNode:addChild(self.m_tabView)
	self.m_tabView:reloadData()
	self.m_tabView:setPosition(cc.p(0, 0))

	local egg_icon =  CCLoadSprite:call("createSprite", "zadan_danzhuan_6_3_.png")
	if egg_icon then 
		self.ui.m_eggNode:addChild(egg_icon)
		egg_icon:setScale(0.2)
	end
	self:setLabel()
	self:initRewardBoxView()
	self:refreshBoxProgress()
	local nowServerTime =  getTimeStamp() 
	self.m_count_time =  EggController:getInstance().m_curDaytime - nowServerTime 

	MyPrint("EggController:getInstance().m_curDaytime =",EggController:getInstance().m_curDaytime,"  nowServerTime = ",nowServerTime,"self.m_count_time ",self.m_count_time )
	if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    end
	self.m_entryId =  cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)

	local list = EggController:getInstance().m_total_list
	for k,v in pairs(list) do 
		if v ~= nil and tonumber(v.state) ~= 0 then 
			self.ui.m_SmahingAllButton:setEnabled(false)  --有杂碎的蛋就不能全部砸
			return true	
		end
	end
	return true
end

function EggRhexisView:update(dt)
	if self.m_count_time <= 0 then 
		if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil
    	end
	end
	self.m_count_time = self.m_count_time - dt
	local str_count = format_time(self.m_count_time )
	self.ui.m_refresh_count:setString(str_count)
	self.ui.m_hammer_count:setString(str_count)
end

function EggRhexisView:gridBoxAtIndex(tab, idx)
	local cell = require("game.eggRhexis.EggRhexisBoxCell"):create()
	cell:refreshCell(self.m_box_data[idx + 1],idx)
	return cell
end

function EggRhexisView:gridAtIndex(table, idx)
	local cell = require("game.eggRhexis.EggRhexisCell"):create()
	cell:refreshCell(nil,idx,self)
	return cell
end

function EggRhexisView:numberOfCellsInTableView(table)
	return 6
end

function EggRhexisView:numberOfCellsInBoxTableView(table)
	return #self.m_box_data
end

function EggRhexisView:numberOfGridsInCell(multiTable)
	return 1
end

function EggRhexisView:gridBoxSizeForTable( ... )
	return 160, 60
end

function EggRhexisView:gridSizeForTable(table)
		return 213, 160
end


function EggRhexisView:setLabel( )
	self.m_gold = GlobalDataCtr.getPlayerGold()
	local left,total = EggController:getInstance():getTypeEggCount()
	local value = string.format("%d",left)
	self.ui.m_eggLabel:setString(value)

	self.ui.m_hammerLabel:setString(CC_CMDITOA(EggController:getInstance():getFreeTime()))
	self.ui.m_laterLabel:setString(EggController:getInstance().m_k10)
	self.ui.m_beforeLabel:setString(EggController:getInstance().m_price_all)
	-- self.ui.m_goldNumLabel:setString(CC_CMDITOA(self.m_gold))--金币getFleeFlushTime

	local flusGold = EggController:getInstance():getFlushGold()
	if tonumber(flusGold) == 0 then 
		self.ui.m_refreshLabel:setString(_lang("175401"))
	else 
		self.ui.m_refreshLabel:setString(_lang_1("107010",flusGold))
	end
	UIComponent:call("updateGold",tonumber(self.m_gold))
end

function EggRhexisView:onCloseClick(pSender, event)
	PopupViewController:call("removePopupView", self)
end

function EggRhexisView:onEnter() 
	UIComponent:call("showPopupView", 4)
	self:setTitleName(_lang("175400"))
	GameController:call("getInstance"):call("showWaitInterface",self.ui.m_listNode)
	EggController:sendGetEgglist()
 	local function onEggListCBack( ref )
        self:onRefreshEggList()
    end
    local function onSmashingAll( ref )
    	self:onSmashingAllCall(ref)
    end
    local function onEggSmashingCallBack( ref )--单独杂碎一个蛋就不能全砸了
		self:setEggCount(ref)
        self.ui.m_SmahingAllButton:setEnabled(false)
        self:showBuff(ref)
        self:onSmashRefresh(ref)
        self:setLabel()

    end
    local handler = self:registerHandler(onEggListCBack)
    local handler2 = self:registerHandler(onSmashingAll)
    local handler3 = self:registerHandler(onEggSmashingCallBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_GET_EGG_INFO")
    CCSafeNotificationCenter:registerScriptObserver(self, handler2,"MSG_SMASHING_EGG_ALL") 
    CCSafeNotificationCenter:registerScriptObserver(self, handler3, "MSG_SMASHING_EGG")

    local function removeBuff( ref )
    	self:removeBuff()
    end
    local handler4 = self:registerHandler(removeBuff)
    CCSafeNotificationCenter:registerScriptObserver(self, handler4,"MSG_REMOVE_BUFF") 

	if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId =  cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    end
end

function EggRhexisView:setEggCount( ref)
	local tbl   = dictToLuaTable(ref)
    local index = tbl.infoDic.pos
    local egg_data = EggController:getInstance().m_total_list[index + 1]
    if tonumber( egg_data.type) == 2 then 
    	EggController:getInstance():setOpenTypedEggAdd(1,index+ 1)
    end
end

function EggRhexisView:onSmashRefresh( ref)
	self:refreshBoxProgress()
	local tbl = dictToLuaTable(ref)
	if tbl.list == nil or #tbl.list <= 1 then 
		return 
	end
	local delay = cc.DelayTime:create(1)
	local function callback2() 	
		EggController:getInstance():setEggList(tbl.list)
		self:doRefreshOperation()
    end
    call2 = cc.CallFunc:create(callback2)
    local sequence = cc.Sequence:create( delay,call2)	
    self:runAction(sequence)
end

function EggRhexisView:onExit( )
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_SMASHING_EGG")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_SMASHING_EGG_ALL")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_GET_EGG_INFO")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_REMOVE_BUFF")

	if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end


function EggRhexisView:removeBuff()
	if self.animationObj2 ~= nil and self.animationObj2:getParent() ~= nil  then 
			self.animationObj2:removeFromParentAndCleanup(true)
			self.animationObj2 = nil 
	end
	MyPrint("EggRhexisView:removeBuff")
end

function EggRhexisView:showBuff( ref )
	MyPrint("EggRhexisView:showBuff")
	local tbl = dictToLuaTable(ref)
	self.m_multiple  =  tbl.multiple
	if self.m_multiple ~= nil then
		if self.animationObj2 ~= nil and self.animationObj2:getParent() ~= nil  then 
			self.animationObj2:removeFromParentAndCleanup(true)
		end
		local utils = cc.FileUtils:getInstance()
		local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
		if tonumber(self.m_multiple) < 5 and tonumber(self.m_multiple)  > 1  then 
			self.m_multiple = 3
		elseif   tonumber(self.m_multiple) >= 5 then 
			self.m_multiple = 5
		end
		local ani_name = string.format("kuangshanx%d_",self.m_multiple )
		-- local dpath = "General/"
		local json ="Spine/other/zadan.json"
		local atlas = dpath .. "GoldEggHammer.atlas"

		local size = self.ui.m_listNode:getContentSize()
		if utils:isFileExist(json) and utils:isFileExist(atlas) then
			self.animationObj2 = IFSkeletonAnimation:call("create", json, atlas)
			MyPrint("showBuff added is ok ani_name  ",ani_name)
			self.ui.m_listNode:addChild(self.animationObj2,65535)
			self.animationObj2:setAnimation(0,ani_name,true)
			self.animationObj2:setPosition(ccp(size.width/2,size.height/2))
			local scalex = size.width/620
			local scaley = size.height/710
			self.animationObj2:setScaleX(scalex)
			self.animationObj2:setScaleY(scaley)
		end
	end
end

function EggRhexisView:onRefreshEggList(  )
	self.ui.m_SmahingAllButton:setEnabled(true)
	if self.m_isInited == true then 
		self.m_tabView:reloadData()
	else
		self:initView()
	end
	self:setLabel()
	GameController:call("getInstance"):call("removeWaitInterface")
end

function EggRhexisView:onSmashingAllCall(ref)
	local tbl = dictToLuaTable(ref)
	local data = tbl.step
	--全砸积分
	self.m_allscore    = tbl.allscore
	self.m_reward_list = tbl.reward
	EggController:getInstance():setEggList(tbl.flushlist)
	if tbl.gold ~= nil then
		self.m_gold  = tbl.gold
	end
	self:playAllSmashingType2()
	--延迟显示奖励
	local delay = 6
    local delayto = cc.DelayTime:create(delay - 0.5)
	local function callback() 
		-- self:onPlayRewardsAll(self.m_reward_list,delay)
    end
    call = cc.CallFunc:create(callback)
    local sequence = cc.Sequence:create( delayto,call)	
    self:runAction(sequence)
    --刷新顶条	
    self:setLabel()
    self:refreshBoxProgress()
end

function EggRhexisView:onPlayRewardsAll( list ,delay)
	if list == nil then
		return 
	end
	local total_reward_array = {}
	local reward_array = {}
	--对列表过滤一下 合并同类并相加
	-- for k,v in pairs(list) do 
	-- 	local reward  = v.reward
	-- 	if reward ~= nil then 
	-- 		for d,one in pairs(reward) do 
	-- 			local index = one.value.itemId
	-- 			-- local index = #total_reward_array
	-- 			if total_reward_array[index] == nil then 
	-- 				table.insert(total_reward_array,index,one)
	-- 			else
	-- 				total_reward_array[index].value.rewardAdd = total_reward_array[index].value.rewardAdd + one.value.rewardAdd
	-- 			end
	-- 		end
	-- 	end
	-- end 
	--整理到一个array 一起显示
	-- for k , v in pairs(total_reward_array) do 
	-- 	local index = #reward_array
	-- 	table.insert(reward_array,index,v)
	-- end
	reward_array = list 
	dump(reward_array,"total_reward_array")
	if reward_array ~= nil then
		local rwdArr = luaToArray(reward_array)
        PortActController:call("flyReward", rwdArr, true)
        RewardController:call("retReward", rwdArr)
    end
end

function EggRhexisView:playAllSmashing(index)
  	
    self.m_entryId =  cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 0.2, false)
    local egg_list = EggController:getInstance().m_egg_node_list
    dump(egg_list,"egg_list")
    self.m_tabView:setTouchEnabled(false)
end

function EggRhexisView:playAllSmashingType2( ... )
    self.m_SmashType = 2
	self:showBigHammer()
   
end

function EggRhexisView:showBigHammer( )
	local utils = cc.FileUtils:getInstance()
	local dpath = cc.FileUtils:getInstance():getWritablePath() .. "dresource/"
	local ani_name = "hammer_"
	-- local dpath = "General/"
	local json  ="Spine/other/zadan.json"
	local atlas = dpath .. "GoldEggHammer.atlas"
	local size  = self.ui.m_listNode:getContentSize()
	if utils:isFileExist(json) and utils:isFileExist(atlas) then
		self.animationObj = IFSkeletonAnimation:call("create", json, atlas)
		MyPrint("animationObj added is ok ani_name  ",ani_name)
		self:addChild(self.animationObj,65535)
		self.animationObj:setAnimation(0,ani_name,false)
		self.animationObj:setPosition(ccp(size.width/2,0))
		self.animationObj:setScale(0.8)
		self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_COMPLETE)
		self.animationObj:registerSpineEventHandler(function(event) self:spineEventHandler(event) end, spEventType.SP_ANIMATION_EVENT)
	end

	if CCCommonUtilsForLua:isIosAndroidPad() then 
		self.animationObj:setPosition(ccp(size.width/2,0))
	end

end

function EggRhexisView:spineEventHandler(event)
	if event ~= nil and event.type == "complete" then
		local ani_name = event.animation
		MyPrint("spineEventHandler called，=" ,ani_name)
		if ani_name == "hammer_" then 
			
			self.animationObj:removeFromParentAndCleanup(true)
		end
	elseif  event ~= nil and event.type == "event" then
		if event.eventData.name == "hit" then
			self:shakeAndClearScreen()
		end
	end
end


function EggRhexisView:clearAll(  )
	local index_list = EggController:getInstance():getCachedStep()
	local egg_cell_list = EggController:getInstance().m_egg_node_list
	for k,v in pairs(egg_cell_list) do 
		local index = tonumber(k)  --从1开始 服务器返回的从0开始
		local egg_cell = v 
	
		if egg_cell ~= nil and egg_cell.m_isBusy  == false then
			self:playOneSmashingClear(egg_cell,index)
		end
	end
end

function EggRhexisView:onRefreshButtonClick(removeConfirm)
	local flusGold = EggController:getInstance():getFlushGold()
	local text = _lang_1("175429",flusGold)
	local m_outof_gold = false
	self.m_gold = GlobalDataCtr.getPlayerGold()
	if tonumber(self.m_gold) < tonumber(EggController:getInstance():getFlushGold()) then 
		text = _lang("104912")
		m_outof_gold = true
	end
	local function confirmFunc()
		if m_outof_gold ==true  then 
			return
		end
		self:doRefreshOperation(true)
	end
	if removeConfirm == true or tonumber(flusGold) == 0 then 
		self:doRefreshOperation(true)
	else
		YesNoDialog:show(text, confirmFunc)
	end
end

function EggRhexisView:doRefreshOperation( bool_send_cmd )
	local cmd  = "goldeggs.flush"
	local size = self.ui.m_listNode:getContentSize()
	local pos = cc.p(size.width/2 - 50,-100)
	local egg_list = EggController:getInstance().m_egg_node_list
	--刷新的时候旧的列表会被清理掉
	local tmp_egg_list = {}
	for i,egg in pairs(egg_list) do
		table.insert(tmp_egg_list,i,egg)
	end
	for k,egg_v in pairs(tmp_egg_list) do
		if egg_v ~= nil then 
			
			local movoto = cc.MoveTo:create(0.5, pos)
			local function callback() 
				egg_v:removeFromParentAndCleanup(true)
    		end
    		call = cc.CallFunc:create(callback)
    		local sequence = cc.Sequence:create( movoto,call)	
     		egg_v:runAction(sequence)	
		end
	end
	
	local delay = cc.DelayTime:create(0.5)
	local function callback2() 	
		if bool_send_cmd == true then 
			EggController:sendGetEgglist(cmd)
			GameController:call("getInstance"):call("showWaitInterface",self.ui.m_bg)
		else
			self:onRefreshEggList()
		end 
    end
    call2 = cc.CallFunc:create(callback2)
    local sequence = cc.Sequence:create( delay,call2)	
    self:runAction(sequence)

end


-- function EggRhexisView:update(t)
	
-- 	local delay = t
-- 	local count = 1
-- 	local index_list = EggController:getInstance():getCachedStep()
-- 	local egg_cell_list = EggController:getInstance().m_egg_node_list
-- 	for k,v in pairs(index_list) do 
-- 		local index = tonumber(v) +1 --从1开始 服务器返回的从0开始
-- 		local egg_cell = EggController:getInstance():getEggCellByIndex(index)

-- 		local egg_data = EggController:getInstance().m_total_list[index ]
-- 		if egg_data then 
-- 			egg_data.state = 1
-- 		end
-- 		if egg_cell ~= nil and egg_cell.m_isBusy  == false then
-- 			self:playOneSmashing(egg_cell,index)
-- 			return 
-- 		else
-- 			MyPrint(" egg_cell is nil ",index)
-- 		end
-- 	end
-- 	self:onRefreshButtonClick()
-- 	self.m_tabView:setTouchEnabled(true)
-- 	self:onPlayRewardsAll(self.m_reward_list,0)
-- 	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
-- end

function EggRhexisView:playOneSmashing(egg_cell,index )
	egg_cell:playSmashing(0.2)
	--播放砸蛋动画的同时刷新积分
	if self.m_allscore ~= nil then 
		local now = index * self.m_allscore/30
		self:refreshBoxProgress()
	end
	self:setLabel()
end

function EggRhexisView:playOneSmashingClear( egg_cell,index  )
	egg_cell:playSmashingClear()
	if self.m_allscore ~= nil then 
		local now = index * self.m_allscore/30
		self:refreshBoxProgress()
	end
	self:setLabel()
end

function EggRhexisView:shakeAndClearScreen()
	local shake = CCShake:call("createWithStrength", 0.4, 16, 13)

    local delay = cc.DelayTime:create(0.7)
	local function callback2() 
		self:clearAll()
    end
    local delay3 = cc.DelayTime:create(0.5)

    local function callback3()
    	-- self:onRefreshButtonClick(true)
    	self:doRefreshOperation()
		self.m_tabView:setTouchEnabled(true)
		self:onPlayRewardsAll(self.m_reward_list,0)
    end

    local call2 = cc.CallFunc:create(callback2)
    local call3 = cc.CallFunc:create(callback3)
    local sequence = cc.Sequence:create( shake,call2,delay3,call3)
    self:runAction(sequence)
end

function  EggRhexisView:onTouchBegan( x,y )
	return true
end

function EggRhexisView:onTouchEnded( x,y )

end

function EggRhexisView:onRankListButtonClick()	
    local lua_path = "game.eggRhexis.EggRankView"
   	package.loaded[lua_path] = nil
  	require(lua_path)
  	PopupViewController:addPopupInView(EggRankView:create("57175"))
end

function EggRhexisView:onRankSmashingAllClick()
	local command = require("game.command.EggSmashingAllCmd"):create()
	command:send()
	GameController:call("getInstance"):call("showWaitInterface",self.ui.m_bg)
	self.ui.m_SmahingAllButton:setEnabled(false)
end

return EggRhexisView
