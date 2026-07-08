require("game.CommonPopup.ActivityDetailBase")

NewResBattleActivityView = class("NewResBattleActivityView", ActivityDetailBase, ActivityShowCellViewDelegate)

NewResBattleShowCell = class("NewResBattleShowCell", ActivityShowCellModel)



function NewResBattleActivityView.create( id )
    MyPrint("NewResBattleActivityView.create")
	local ret = NewResBattleActivityView.new(id)
	if ret:initSelf() ~= true then
        MyPrint("not true !!!!!")
		ret = nil 
	end
    MyPrint("NewResBattleActivityView.create end ", ret)
	return ret
end

function NewResBattleActivityView:ctor( id )
	ActivityDetailBase.ctor(self, id)
end

function NewResBattleActivityView:initSelf(  )
	MyPrint("NewResBattleActivityView:initSelf")
	local obj = self:getObj()
	if nil == obj then
		return false
	end

	local proxy = cc.CCBProxy:create()
    local ccbiUrl = "ActivityResBattleViewNew"
    local node = CCBReaderLoad(ccbiUrl, proxy, self)
    self:addChild(node)

    self.m_cutDownTipLabel:setColor(cc.c3b(147, 122, 92))

    self.total = 0

    -- 149612	王国秘藏分布
    CCCommonUtilsForLua:call("setButtonTitle", self.m_btn, getLang("149612"))
    local nowtime = GlobalData:call("getWorldTime")

    -- NONE_STATE(0),// 活动没开始
--         WAITING_STATE(1),// 准备阶段
--         COLLECT_STATE(2),// 采集阶段
    local stage = obj.state
    if stage == 2 then
    	-- 此时显示资源田数量
    	-- 149603	尊敬的领主大人，一大拨王国秘宝出现在世界上。
    	local str = getLang("149603") .. "\n"
    	-- 149604	当前密宝剩余状况：
    	str = str .. getLang("149604") .. "\n"



    	-- 1;3|2;4|3;5这种形式。1
    	local remainResInfo = obj.remainResInfo
    	remainResInfo = string.split(remainResInfo, "|")
    	local t = {}
    	for i,v in ipairs(remainResInfo) do
    		v = string.split(v, ";")
    		if #v == 2 then
    			local key = CCCommonUtilsForLua:call("getPropById", v[1], "quality")
                if "" == key then
                    key = 0
                else
                    key = tonumber(key)
                end
    			t[key] = (t[key] or 0) + tonumber(v[2])
    			self.total = self.total + tonumber(v[2])
    		end
    	end
    	local names = require("game.resBattleNew.NewResBattleTileColorName")
    	for i=1,#names do
    		-- 149650  {0}还剩下{1}个
    		str = str .. getLang("149650", getLang(names[i]), tostring(t[i] or 0)) .. "\n"
    	end

    	local labelwidgt = ActivityScrollLabelwidget.new(str, self.m_listNode2:getContentSize())
		self.m_listNode2:addChild(labelwidgt)

		local view = ActivityShowCellView.new(self)
		view:setTitle(getLang("149604"))
		view:reloadData()
		self.m_jumpNode:addChild(view)

		-- self.m_btn:setVisible(true)
	else

		local str = getLang("149602")
		local labelwidgt = ActivityScrollLabelwidget.new(str, self.m_listNode1:getContentSize())
		self.m_listNode1:addChild(labelwidgt)

		-- self.m_btn:setVisible(false)
	end
    
    if stage == 1 or stage == 2 then
        self.m_btn:setVisible(true)
    else
        self.m_btn:setVisible(false)
    end

	local function onNodeEvent( event )
		if event == "enter" then
			self:onEnter()
	    elseif event == "exit" then
			self:onExit()
	    end
	end
	self:registerScriptHandler(onNodeEvent)
    MyPrint("NewResBattleActivityView:initSelf end")
    return true
end

function NewResBattleActivityView:onClickBtn(  )
	MyPrint("NewResBattleActivityView:onClickBtn")

	local obj = self:getObj()
	if nil == obj then
		return
	end

	local idx = obj.centerPoint

    local sceneId = SceneController:call("getCurrentSceneId")
    if sceneId == 11 then
        PopupViewController:call("forceClearAll", true)
        WorldMapView:call("instance"):call("onTouchMiniBtn")
    else
        if DynamicResourceController2:call("checkDynamicResource", "miniMapView") == true then
            AllianceManager:call("setGoToWorldType", 4)
        end
        SceneController:call("gotoScene", 11, false, true, tonumber(idx))
    end
end

-- 使用者必须重载
function NewResBattleActivityView:cellCount(view)
	return 1
end

function NewResBattleActivityView:createCellAtIdx(view, idx)
    MyPrint("ActivityResBattleView:createCellAtIdx", idx)

	return NewResBattleShowCell.new(self.total)
end

function NewResBattleActivityView:onEnterFrame(  )
	local obj = self:getObj()
    if nil == obj then
        return 
    end

    local now = GlobalData:call("getWorldTime")
    local endTime = obj:getProperty("endTime")
    local left = endTime - now
    left = math.max(0, left)

    self.m_cutDownLabel:setString(format_time(left))
     -- NONE_STATE(0),// 活动没开始
--         WAITING_STATE(1),// 准备阶段
--         COLLECT_STATE(2),// 采集阶段

-- 149648  距离准备阶段
-- 149649  距离本轮活动结束
-- 149651  距离采集阶段
    local stage = obj.state
    if stage == 0 then
    	self.m_cutDownTipLabel:setString(getLang("149648"))
	elseif stage == 1 then
		self.m_cutDownTipLabel:setString(getLang("149651"))
	elseif stage == 2 then
		self.m_cutDownTipLabel:setString(getLang("149649"))
	end
end

function NewResBattleActivityView:onEnter(  )
	self:onEnterFrame()
	self.entry = tonumber(cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 0.5, false))
end

function NewResBattleActivityView:onExit(  )
	cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
end







--------------------------------------------ResBattleShowCell----------------------------------
--------------------------------------------ResBattleShowCell----------------------------------
--------------------------------------------ResBattleShowCell----------------------------------

function NewResBattleShowCell:ctor( total )
    MyPrint("NewResBattleShowCell:ctor", total)
    CCLoadSprite:call("doResourceByWorldIndex", 4, true)

	self.m_type = t
	local iconStr = "ziyuanzhan_02.png"
	local num = total

	ActivityShowCellModel.ctor(self, nil, iconStr, num)

    self.startTouchPt = cc.p(0, 0)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function NewResBattleShowCell:onTouchBegan( x, y )
	self.startTouchPt = cc.p(x, y)
	if isTouchInside(self.m_touchNode, x, y) then
		return true
	end
	return false
end

function NewResBattleShowCell:onTouchEnded( x, y )
    local obj = ActivityController:call("getActObj", "57158")
    if nil == obj or nil == obj.centerPoint or 0 >= obj.centerPoint then
        return
    end

	if isTouchInside(self.m_touchNode, x, y) then
		if SceneController:call("getCurrentSceneId") == 11 then
            WorldMapView:call("gotoTilePoint", obj.centerPoint)
        else
            SceneController:call("gotoScene", 11, false, true, obj.centerPoint)
        end
        PopupViewController:call("forceClearAll", true)
	end
end