PlotCheckinStarAnim = class("PlotCheckinStarAnim", function(  )
	return PopupBaseView:create()
end)

function PlotCheckinStarAnim:create(param)
    local view = PlotCheckinStarAnim.new()
    utils.getExtendClass( "Template_ui" ):create(view,"PlotCheckinStarAnim.ccbi",0)
    if view:initView(param) then 
        return view
    end 
end 
function PlotCheckinStarAnim:initView(param)
    MyPrint("PlotCheckinStarAnim:init")
	self:setHDPanelFlag(true)
	local winsize = cc.Director:getInstance():getIFWinSize()
	self:setContentSize(winsize)
    self.ui.m_plotTitle:setString(getLang(param.title))

    local touchLayer = cc.Layer:create()
    local function onTouch(eventType, x, y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:addChild(touchLayer)
    touchLayer:setTouchEnabled(true)
    touchLayer:registerScriptTouchHandler(onTouch)
    touchLayer:setSwallowsTouches(false)
    self:showAnim()
	return true
end

function PlotCheckinStarAnim:initSpine()
    self.ui.m_spineNode:setVisible(true)
    local appearAnim = utils.createSpine("sk_plotCheckin_appear","animation","sk_plotCheckin_appear")
	if appearAnim then
        appearAnim:setPosition(cc.p(0,0))
        appearAnim:setAnimation(0,"animation",false)
        appearAnim:registerSpineEventHandler(function(event) 
            self.ui.m_spineNode:setVisible(false)
        end, spEventType.SP_ANIMATION_COMPLETE)
		self.ui.m_spineNode:addChild(appearAnim)
	end
end

function PlotCheckinStarAnim:showAnim()
    self.endTime = 1
    self.starTime = 0
    local function changeImageOpacityAndScale(node)
        node:setOpacity(0)
        node:setScale(0)
        local fadeIn = cc.FadeTo:create(0.3, 255)
        local scaleUp = cc.ScaleTo:create(0.3, 1)
        local spawn1 = cc.Spawn:create(fadeIn, scaleUp)
        local delay = cc.DelayTime:create(0.8)
        local fadeOut = cc.FadeTo:create(0.5, 0)
        local scaleDown = cc.ScaleTo:create(0.5, 0)
        local spawn2 = cc.Spawn:create(fadeOut, scaleDown)
        local sequence = cc.Sequence:create(spawn1, delay, spawn2)
        node:runAction(sequence)
    end
    self:initSpine()
    changeImageOpacityAndScale(self.ui.m_bg)
    changeImageOpacityAndScale(self.ui.m_plotTitle)
    self.v_scheduleId = self:getScheduler():scheduleScriptFunc(function(dt) self:updateStamp() end, 1, false)
end

-- 更新剩余时间
function PlotCheckinStarAnim:updateStamp()
    
    if self.starTime < self.endTime then
        self.starTime = self.starTime + 1
    else
        if self.v_scheduleId then
            self:onCloseClick()
        end
    end
end

function PlotCheckinStarAnim:onCloseClick()
    gNotifierCenter:trigger("PlotCheckin_starAnimClose",true)
    if self.v_scheduleId then
        self:getScheduler():unscheduleScriptEntry(self.v_scheduleId)
    end
    self:call("closeSelf")
end

function PlotCheckinStarAnim:onEnter() 
    
end

function PlotCheckinStarAnim:onExit()
    
end

function PlotCheckinStarAnim:onTouchBegan(x, y)
    return true
end

function PlotCheckinStarAnim:onTouchEnded(x, y)
    self:onCloseClick()
end

return PlotCheckinStarAnim