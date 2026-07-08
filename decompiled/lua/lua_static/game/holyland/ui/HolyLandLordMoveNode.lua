

local HolyLandLordMoveNode = class("HolyLandLordMoveNode", function()
	return cc.Layer:create()
end)

function HolyLandLordMoveNode:create()
	local node = HolyLandLordMoveNode.new()
	if (node:initNode()) then
		return node
    end
    return nil
end


function HolyLandLordMoveNode:initNode()
    local ret = true;
    local proxy = cc.CCBProxy:create()
    self.node = CCBReaderLoad("ccbi/HolyLandLordMoveNode.ccbi", proxy, self)
    self:addChild(self.node)
    self:setContentSize(CCSize(100, 100))    
    
   
     self.m_data = data
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)

    -- registerTouchHandler(self)
    self:setSwallowsTouches(false)

    self:initTouchLayer()
    self:setData()
    return ret
end

function HolyLandLordMoveNode:initTouchLayer()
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
    self.touchLayer:registerScriptTouchHandler(touchHandle)
    self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(false)
end


function HolyLandLordMoveNode:onTouchBegan(x, y)
    if isTouchInside(self.m_headSp, x, y) then
        self.m_touchPoint = ccp(x, y)
        return true
    end

    return false
end

function HolyLandLordMoveNode:onTouchMoved(x, y)
    
end

function HolyLandLordMoveNode:onTouchEnded(x, y)
    if not isTouchInside(self.m_headSp, x, y) then
        return
    end
    gNotifierCenter:trigger("require_locate_to_lord_ball")

    local lord = HolyLandController.getInstance():getLordData()
    if lord.user.state == 1 then
        -- 正在迁城
        local cityConfig = HolyLandController:getInstance():getConfigModel():getCityConfigByIndex(tonumber(lord.user.nodeId))
        local deltaTime = self.m_endTime - getTimeStamp()
        local dialog = Drequire("game.holyland.ui.HolyLandYesNoDlg").new(getLang("53108110"),                       -- 迁城撤回
                                                                    getLang("53108109", getLang(cityConfig.name)),  -- 正在迁城中,确定取消前往{0}吗?
                                                                    getLang("101274"),                              -- 确定
                                                                    getLang("108532"),                              -- 取消
                                                                    getLang("53108111"),                            -- 迁城已结束
                                                                    function()
            HolyLandController:getInstance():getCmdManager():reqRecall()
        end, nil, deltaTime)
        PopupViewController:addPopupView(dialog)
    elseif lord.user.state == 2 then
        -- 正在取消迁城的途中
        print("already move back, do nothing")
    end
end

function HolyLandLordMoveNode:setData()
  
    
end

function HolyLandLordMoveNode:onUserMove(param)
    local lord = HolyLandController.getInstance():getLordData()
    if lord and param.uid == lord.user.uid then
        self.m_endTime = tonumber(param.endTime)/1000
        self:setVisible(true)
    end
    
end

function HolyLandLordMoveNode:onUserMoveFinished(param)
    local lord = HolyLandController.getInstance():getLordData()
    if lord and param.uid == lord.user.uid then
        self.m_endTime = nil
        self:setVisible(false)
    end
    
end

function HolyLandLordMoveNode:onInitFinish()
    local lord = HolyLandController.getInstance():getLordData()
    if lord then
        local lordType = HolyLandController.getInstance():getLordTypeByUid(lord.user.uid)
   
        local sf = CCLoadSprite:call("getSF", "qiancheng_di_xiao"..lordType..".png")
        self.m_headSp:setSpriteFrame(sf)
        if lord.user.endTime then
            self.m_endTime = tonumber(lord.user.endTime)/1000
        end
    end
end

function HolyLandLordMoveNode:onEnter()
    
    gNotifierCenter:listen("push.sanctuary.user.move.over", self.onUserMoveFinished, self)
    gNotifierCenter:listen("push.sanctuary.user.move", self.onUserMove, self)
    gNotifierCenter:listen("push.sanctuary.user.back.over", self.onUserMoveFinished, self)
    gNotifierCenter:listen("push.sanctuary.user.back", self.onUserMove, self)
    --registerScriptObserver(self, self.refreshStage, "push.sanctuary.fight.state")
     self.m_entryId = self:getScheduler():scheduleScriptFunc(function(dt) 
        if not tolua.isnull(self) then
            self:update(dt) 
        end
    end, 1, false)
end

function HolyLandLordMoveNode:onExit()
    
    gNotifierCenter:ignore("push.sanctuary.user.move.over", self.onUserMoveFinished, self)
    gNotifierCenter:ignore("push.sanctuary.user.move", self.onUserMove, self)
    gNotifierCenter:ignore("push.sanctuary.user.back.over", self.onUserMoveFinished, self)
    gNotifierCenter:ignore("push.sanctuary.user.back", self.onUserMove, self)
   
    self:getScheduler():unscheduleScriptEntry(self.m_entryId)
end

function HolyLandLordMoveNode:update()
    local curTime = getTimeStamp()  
    if self.m_endTime == nil then
        return
    end
    --local stage = self:getStageDes()
    if curTime >= self.m_endTime then
        -- 结束
        self.m_timeLbl:setString("00:00:00")
        return
    elseif curTime < self.m_endTime then
        -- 剩余时间
        self.m_timeLbl:setString(format_time(self.m_endTime - curTime))
    end

    --self.ui.m_timeLbl:setString(string.format("%d-%d", curTime, self.m_endTime))
end


return HolyLandLordMoveNode