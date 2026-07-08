-- 无尽的试炼关卡详情view
local PveLevelDetailInfoView = class("PveLevelDetailInfoView",
function()
    return PopupBaseView:create()
end)

function PveLevelDetailInfoView:create(level)
    local view = PveLevelDetailInfoView.new()
    Drequire("game.Training.PveLevelDetailInfoView_ui"):create(view, 0)
    if view:initView(level) == false then
        return nil
    end
    return view
end

function PveLevelDetailInfoView:initView(level)
    self.level = level
    callItSelfCallFunc(LuaController, "doResourceByCommonIndex", 3, true)
    CCLoadSprite:call("doResourceByCommonIndex", 204, true)
    CCLoadSprite:call("loadDynamicResourceByName", "CivilizationCarnival_face")
    self:initTouchLayer()
    self:sendCmdGetData()
end

function PveLevelDetailInfoView:initList(tbl)
    self.ui.m_aListNode:removeAllChildren()
    self.scrollView = CCScrollView:create(self.ui.m_aListNode:getContentSize())
    self.scrollView:setDirection(kCCScrollViewDirectionVertical)
    self.scrollView:setPosition(cc.p(0,0))
    self.ui.m_aListNode:addChild(self.scrollView)

    self.totalH = 0
    if tbl and tbl.topList then
        local height = 0
        local len = #tbl.topList
        for k=len, 1, -1 do
            local v = tbl.topList[k]
            v.level = self.level
            v.seeCost = tbl.seeCost
            v.payed = tbl.payed 
            local cell = Drequire("game.Training.PveLevelDetailInfoCell"):create()
            cell:setData(v, k)
            self.scrollView:addChild(cell)
            cell:setPosition(cc.p(0, height))
            height = height + cell:getCellHeight()
            
        end
        self.totalH = height
    end

    self.scrollView:setContentSize(cc.size(self.ui.m_aListNode:getContentSize().width,self.totalH));
    self.scrollView:setContentOffset(ccp(0, self.ui.m_aListNode:getContentSize().height - self.totalH));
end

function PveLevelDetailInfoView:initNodeEvent()
    local function onNodeEvent(event)
        if event == "enter" then
            self:onEnter()
        elseif event == "exit" then
            self:onExit()
        end
    end
    self:registerScriptHandler(onNodeEvent)
end

function PveLevelDetailInfoView:onEnter()
    registerScriptObserver(self, self.sendCmdGetData, "MsgPveLevelDetailInfoView")
    registerScriptObserver(self, self.closeSelf, "MsgHeroPveCheckTop1Report")
    if self.entery ~= nil then
        self.entery = nil
    end      
    self.entery = tonumber(self:getScheduler():scheduleScriptFunc(function(dt) self:updateTime(dt) end, 1, false))  
    self:updateTime(0)
end

function PveLevelDetailInfoView:onExit()
    unregisterScriptObserver(self, "MsgPveLevelDetailInfoView")
    unregisterScriptObserver(self, "MsgHeroPveCheckTop1Report")
    if self.entery then
		self:getScheduler():unscheduleScriptEntry(self.entery)
		self.entery = nil
    end 
end

function PveLevelDetailInfoView:updateTime(t)
	local now = WorldController:call("getInstance"):call("getTime")

    if self.endTime and self.endTime > now then
        local timeLeft = self.endTime - now > 0 and self.endTime - now or 0
        self.ui.m_titleLabel6:setString(getLang("52052088") .. CC_SECTOA(timeLeft/1000)) 
    else
        self.ui.m_titleLabel6:setString(getLang("")) 
    end
end

function PveLevelDetailInfoView:sendCmdGetData()
    local this = self
    utils.requestServer( 'endlessChall.getTopView', {{"stage",CCInteger:create(this.level)}}, nil, function ( tbl )
        -- dump( tbl, 'endlessChall.getTopView,,,' , 10)
        this:initText(tbl)
        this.endTime = tonumber(tbl.endTime) or 0
        this:initList(tbl)
    end )
end

function PveLevelDetailInfoView:initText(tbl)
    self.ui.m_titleLabel1:setString(getLang("52052082", self.level))   
    self.ui.m_titleLabel2:setString(getLang("52052083")) 
    self.ui.m_titleLabel3:setString(tbl.firstPassName or "")  
    local passTime = tonumber(tbl.passTime) or 0
    if passTime ~= 0 then
        local timeStr = string.format( "%s %s",CCCommonUtilsForLua:call("timeStampToYMD", passTime/1000), CCCommonUtilsForLua:call("timeStampToHour", passTime/1000) ) 
        self.ui.m_titleLabel4:setString(getLang("52052084") .. timeStr)    
    end
    self.ui.m_titleLabel5:setString(getLang("52052085"))     
end

function PveLevelDetailInfoView:initTouchLayer()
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

function PveLevelDetailInfoView:onTouchBegan(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        return true
    end

    return false
end

function PveLevelDetailInfoView:onTouchMoved(x, y)

end

function PveLevelDetailInfoView:onTouchEnded(x, y)
    if not isTouchInside(self.ui.m_touchNode,x,y) then
        self:closeSelf()
    end
end

function PveLevelDetailInfoView:onBtnInfo()
	local params = {}
	params.title = getLang("140236")
	params.info = getLang("52052087") 
	local view = Drequire("game.DressIntroduction.CommonInfoViewNew"):create(params)
	PopupViewController:addPopupView(view)
end

return PveLevelDetailInfoView