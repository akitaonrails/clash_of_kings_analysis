


local KingdomMilepostGainView = class("KingdomMilepostGainView",  function( )
    return PopupBaseView:create()
end)

function KingdomMilepostGainView:create(data)
    local view = KingdomMilepostGainView.new()
    Drequire("game.KingdomMilepost.gain.KingdomMilepostGainView_ui"):create(view, 0)
    if view:initView(data) then
        return view
    end
    return nil
end

function KingdomMilepostGainView:initView(data)

    self.ui.m_des:setString(getLang("683921"))
    self.ui:setTableViewDataSource("m_effectList", data.effects)

    self.ui.m_label1:setString(getLang("683922"))
    self.ui.m_label2:setString(getLang("683923"))
    self.ui.m_label3:setString(getLang("683924"))

    -- local now = GlobalData:call("getWorldTime")
    self.leftTime = data.effects[1].stageBuffEndTime
   
    if self.leftTime <= 0 then 
        self.ui.m_timeLabel:setColor(cc.c3b(255, 35, 35))
        self.ui.m_stateLabel:setColor(cc.c3b(255, 35, 35))
        self.ui.m_timeSpr:setVisible(false)
        self.ui.m_timeLabel:setString(getLang("4249604"))--4249604=已结束
        self.ui.m_stateLabel:setString( getLang("683926")) --683926=增益已过期
    else
        self.ui.m_timeLabel:setColor(cc.c3b(255, 255, 255))
        self.ui.m_stateLabel:setColor(cc.c3b(46, 136, 82))
        self.ui.m_timeSpr:setVisible(true)
        self.ui.m_stateLabel:setString( getLang("683925")) --683925=增益生效中
        self.ui.m_timeLabel:setString(CC_SECTOA(self.leftTime))
        self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    end
    

    local function onTouch(eventType, x,y)
        if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		else
			self:onTouchEnded(x, y)
		end
    end
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setTouchEnabled(true)
    return true
end

function KingdomMilepostGainView:updateTime()
    if self.leftTime <= 0 then 
        -- 任务结束了
        self.ui.m_timeLabel:setColor(cc.c3b(255, 35, 35))
        self.ui.m_stateLabel:setColor(cc.c3b(255, 35, 35))
        self.ui.m_timeSpr:setVisible(false)
        self.ui.m_timeLabel:setString(getLang("4249604"))--4249604=已结束
        self.ui.m_stateLabel:setString( getLang("683926")) --683926=增益已过期
        unscheduleLuaScriptFunc(self.entry)
        return
    end

    self.ui.m_timeLabel:setString(CC_SECTOA(self.leftTime))
    self.leftTime = self.leftTime - 1
end

function KingdomMilepostGainView:onExit()
    if self.entry ~= nil then 
        unscheduleLuaScriptFunc(self.entry)
    end
end


function KingdomMilepostGainView:onTouchBegan(x, y)
	self.touchType = 0
    if isTouchInside(self.ui.m_touchLayer,x,y) then
        self.touchType = 1
        self.touchPoint = ccp(x, y)
    end    
	return true
end

function KingdomMilepostGainView:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x, y)) > 10 then return end
    if isTouchInside(self.ui.m_touchLayer,x,y) and self.touchType == 1 then
        self:call("closeSelf")
    end
end

return KingdomMilepostGainView