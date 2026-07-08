
local ActivityThreeYearPopupView = class("ActivityThreeYearPopupView", 
	function() 
		return PopupBaseView:create() 
	end
)
local LibaoCommonFunc = require("game.LiBao.LibaoCommonFunc")
function ActivityThreeYearPopupView:create(data,index)
	MyPrint("-------call ActivityThreeYearPopupView:create -----")
	local view = ActivityThreeYearPopupView.new()
	require("game.ThreeYearsActivity.HappyBag.ActivityThreeYearPopupView_ui"):create(view,1)
	if view:initBaseView(data,index) == false then 
	 	view = nil 
	end

	return view
end

function ActivityThreeYearPopupView:initBaseView()
	self.d_time = 2000
	self.seconds= 100
	self.m_index = 1
	self.cost_gold = 0
	self.m_rareDic = {}
	self:initTouch()
	self.ui.m_titleLabel:setString(_lang("152554"))
	self.ui.m_desLabel:setString(_lang("152556"))
	self.ui.m_refDesLabel:setString(_lang("152558"))
	self.ui.m_nextLabel:setString(_lang_1("152559","00:00"))
	self.ui.m_refLabel:setString(_lang("152557"))
	-- self.ui.m_randomButton:setTitleForState(_lang("152560"),cc.CONTROL_STATE_NORMAL)
	-- self.ui.m_getButton:setTitleForState(_lang("152562"),cc.CONTROL_STATE_NORMAL)
	self.ui.m_randomLabel:setString(_lang("152560"))
	self.ui.m_randomNumLabel:setString("0")
	self.ui.m_getTittllelbl:setString(_lang("152562"))
	self:sendData()
	callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 11, true)
	return true
end

function ActivityThreeYearPopupView:initView()
	self.m_index = 1
	self.seconds= ActivityTYController:getInstance().cost
	self.ui.m_getButton:setEnabled(true) 
	self.ui.m_listNode:removeAllChildren()
	self.ui.m_goldIcon:setVisible(true)
    self.ui.m_CostGoldlbl:setVisible(true)
	local list =  ActivityTYController:getInstance().m_rewarditem_list--{'211453','211454','211453','211453','211453','211453'}
	for i = 1,6 do 
		if list[i] == nil then 
			MyPrint("err with the rewardlist")
			return false
		end
		local value_str = string.split(list[i], ";")
		if #value_str >= 2 then 
			local item_id = value_str[1]
			local rare    = value_str[2]
			self.m_rareDic[item_id] = rare
			self:initReward(item_id)
		end
	end
	dump(self.m_rareDic,"self.m_rareDic")
	local now_time = getTimeStamp()
	MyPrint("now time  = ",getTimeStamp(),"end time =",ActivityTYController:getInstance().end_Time)
	if tonumber(ActivityTYController:getInstance().end_Time)  == 0 or  tonumber(ActivityTYController:getInstance().end_Time ) < now_time then 
		self.d_time = 0
		self.ui.m_getButton:setEnabled(true) 
	else
		self.d_time = ActivityTYController:getInstance().end_Time - now_time
	end
	local refreshgold =  ActivityTYController:getInstance().refreshgold
	local rate = ActivityTYController:getInstance().rate
	if refreshgold == 0 then 
		self.ui.m_refLabel:setString(_lang("152557"))
	end
	if tonumber(rate) > 1 then 
		self.ui.m_radomNumLabel:setString(rate)
	end
	self.ui.m_refNumLabel:setString(refreshgold)
	self.ui.m_randomNumLabel:setString(ActivityTYController:getInstance().rategold)
	if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
        self.m_entryId = nil 
    end
    self.m_entryId = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function(dt) self:update(dt) end, 1, false)
    self.ui.m_randomButton:setEnabled(true)
    self.ui.m_refNumLabel:setString(ActivityTYController:getInstance().refreshgold)
    self.ui.m_randomButton:setEnabled(true)
    self:refreshLabel()
	return true
end	

function ActivityThreeYearPopupView:showItemIcon(item_id,index,israre,count)
	local iconSize = 80
	local i = index
		local itemData = {
                type = 0,
                itemId = item_id,
                num = count
                }
                local icon_node = CCNode:create()
        LibaoCommonFunc.createItemInfoShow(itemData, icon_node, iconSize,nil,nil,nil,true,self.ui.m_iconListNode)
        self.ui.m_listNode:addChild(icon_node)
        icon_node:setPosition(cc.p(i * (iconSize + 6) - iconSize/2 - 8,iconSize/2))
        if israre == "1" then --稀有
        	ccbiURL = "ccbi/ActivityThreeYearPopupCell.ccbi"
        	local  node = CCNode:create()
        	local proxy = cc.CCBProxy:create()
    		local nodeccb = CCBReaderLoad(ccbiURL,proxy, node)
    		if nodeccb ~= nil then
    			MyPrint("ccbi/ActicityThreeYearPopupCell.ccbi is loaded ok ")
    			icon_node:addChild(nodeccb,65535)
    			nodeccb:setPosition(cc.p(-iconSize/2,-iconSize/2))
    		else
    			MyPrint("load ccb error showItemIcon ")
       		end

       		-- local frame = Drequire("game.ThreeYearsActivity.HappyBag.ActivityThreeYearPopupCell"):create(nil,nil)
       		-- icon_node:addChild(frame,65535)
    	end
end

function ActivityThreeYearPopupView:getRewardDetailBack( ref )
	if nil == ref then 
		print("ActivityThreeYearPopupView:getRewardDetailBack ref is nil")
		return 
	end
	local rwdId = ref:getCString()
	MyPrint("getRewardDetailBack = ",rwdId)
	local rwd = GlobalData:call("getCachedRewardData", rwdId)
	local rwd_data = arrayToLuaTable(rwd)
	dump(rwd_data," ActivityThreeYearPopupView:getRewardDetailBack")
	if self.m_rareDic[rwdId] == nil or  self.m_index > 6 then 
		return 
	end
	for k,data in pairs(rwd_data) do
		local item_id = data.value.id
		-- self:showItemIcon(item_id,self.m_index,"1",data.value.num)--m_rareDic存的是奖励ID
		self:showItemIcon(item_id,self.m_index,tostring(self.m_rareDic[rwdId]),data.value.num)--m_rareDic存的是奖励ID
		MyPrint("item_id =",item_id,"raredic = ",self.m_rareDic[rwdId])
		self.m_index = self.m_index + 1
		ActivityTYController:getInstance():addRewardData(data)
	end
end

function ActivityThreeYearPopupView:initReward(reward_id )
	MyPrint("ActivityThreeYearPopupView:initReward =",reward_id)
	local rwd = GlobalData:call("getCachedRewardData", reward_id)
	local rwdData = arrayToLuaTable(rwd)
	if #rwdData == 0 then 
		GlobalData:call("checkAndRequestRewardData", reward_id)
	else
		self:getRewardDetailBack(CCString:create(reward_id))
	end
end

function ActivityThreeYearPopupView:update(t)
	if self.d_time < 0 then 
		self.d_time = 0 
        self:onTimeOver()
        return 
	end
	self.d_time = self.d_time - t
	self:refreshLabel()
end

function ActivityThreeYearPopupView:refreshLabel()
	local str_left_time = format_time(self.d_time)
	self.ui.m_nextLabel:setString(_lang_1("152559",str_left_time))
	self.cost_gold = math.ceil(self.d_time/self.seconds)
	self.ui.m_CostGoldlbl:setString(self.cost_gold)
end

function ActivityThreeYearPopupView:sendData()
	Drequire("game.ThreeYearsActivity.HappyBag.ActivityThreeYearBagCmd")
	local cmd = ActivityThreeYearBagCmd:create()
	cmd:send()
	MyPrint("send ActivityThreeYearBagCmd")
end

function ActivityThreeYearPopupView:initTouch( ... )
	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
	end
	local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
end

function ActivityThreeYearPopupView:onTouchBegan(x, y)
	if touchInside(self.ui.m_touchNode ,x,y) then 
		return false
	end
	return true
end




function ActivityThreeYearPopupView:onTouchEnded(x,y)
	PopupViewController:call("removePopupView", self)
end

function ActivityThreeYearPopupView:onEnter()
	local function onRefreshList( ref )
        self:onRefreshList(ref)
    end
   	local handler = self:registerHandler(onRefreshList)
     CCSafeNotificationCenter:registerScriptObserver(self, handler, "MSG_REFRESH_HAPPYBAG_LIST")

    local function onGetRwdDetailBack( ref )
        self:getRewardDetailBack(ref)    
    end
    local handler1 = self:registerHandler(onGetRwdDetailBack)
    CCSafeNotificationCenter:registerScriptObserver(self, handler1, "MSG_GET_REWARD_DETAIL_BACK")

    local function refreshRate( ref )
    	local rate = ActivityTYController:getInstance().rate
		if tonumber(rate) > 1 then 
			self.ui.m_rate_label:setString(rate)
		end
    end 
    local handler2 = self:registerHandler(refreshRate)
    CCSafeNotificationCenter:registerScriptObserver(self, handler2, "MSG_REFRESH_RATE")
end

function ActivityThreeYearPopupView:onTimeOver()
	self.ui.m_getButton:setEnabled(true)
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
    self.m_entryId = nil
    self.ui.m_goldIcon:setVisible(false)
    self.ui.m_CostGoldlbl:setVisible(false)
    self:refreshLabel() 
end

function ActivityThreeYearPopupView:onRefreshList(ref)
	MyPrint("ActivityThreeYearPopupView:onRefreshList")
	self:initView()
end

function ActivityThreeYearPopupView:onExit()
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_REFRESH_HAPPYBAG_LIST")
	CCSafeNotificationCenter:unregisterScriptObserver(self, "MSG_REFRESH_RATE")
	if self.m_entryId then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.m_entryId)
    end
end

function ActivityThreeYearPopupView:onHelpButtonClick( pSender )
	MyPrint(__FUNC__())
	-- FaqHelper:call("getInstance"):call("showSingleFAQ", "45267")
	local text = _lang("152555")
	 YesNoDialog:show(text, nil)
end

function ActivityThreeYearPopupView:onRefreshButtonClick( pSender,event  )
	-- local cmd = require("game.ThreeYearsActivity.HappyBag.ActivityRefreshCmd"):create()
	local cmd = ActivityRefreshCmd:create()
	cmd:send()
	MyPrint("send ActivityRefreshCmd")
	self.ui.m_randomButton:setEnabled(false)
end

function ActivityThreeYearPopupView:onRandomButtonClick( pSender,event  )
	local cmd = ActivityRadomCmd:create()
	cmd:send()
	MyPrint("send ActivityRadomCmd")
end

function ActivityThreeYearPopupView:onGetButtonClick( pSender,event  )
	
	MyPrint("ActivityOpenLuckyBagCmd ActivityOpenLuckyBagCmd")
	-- self.ui.m_getButton:setEnabled(false)
	local function  confirmFunc( )
		local cmd = ActivityOpenLuckyBagCmd:create()
		cmd:send()
	end
	if self.d_time > 0 then 
		local text = _lang_1("152624",self.cost_gold)
		YesNoDialog:show(text, confirmFunc)
	else
		confirmFunc()
	end
	self.ui.m_getButton:setEnabled(false)
end
--------------------------------------------------------------------------------------------------------------------------

-- local ActicityThreeYearPopupCell = class("ActicityThreeYearPopupCell", 
-- 	function() 
-- 		return PopupBaseView:create() 
-- 	end
-- )

-- function ActicityThreeYearPopupCell:create(data,index)
-- 	local cell = ActicityThreeYearPopupCell.new()
-- 	require("game.ThreeYearsActivity.HappyBag.ActicityThreeYearPopupCell_ui"):create(view,1)
-- 	if cell:init(data,index) == false then 
-- 	 	cell = nil 
-- 	end
-- end

-- function ActicityThreeYearPopupCell:init(data,index)
-- 	return true
-- end
return ActivityThreeYearPopupView
