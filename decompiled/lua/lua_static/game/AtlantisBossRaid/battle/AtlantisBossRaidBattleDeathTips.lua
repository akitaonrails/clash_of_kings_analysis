

local AtlantisBossRaidBattleDeathTips = class("AtlantisBossRaidBattleDeathTips", 
function()
    return PopupBaseView:create()
end
)

function AtlantisBossRaidBattleDeathTips:create(map, x, y)
    local view = AtlantisBossRaidBattleDeathTips.new()
    Drequire("game.AtlantisBossRaid.battle.AtlantisBossRaidBattleDeathTips_ui"):create(view, 0)
    if view:initView(map, x, y) then
        return view
    end
end

function AtlantisBossRaidBattleDeathTips:initView(map, x, y)
    self.ui.m_des:setString(getLang("52585105")) --52585105=你被怪物消灭了
    CCCommonUtilsForLua:setButtonTitle(self.ui.m_okBtn, getLang("52585106")) --52585106=正在复活中
    self.map = map
    self.x = x 
    self.y = y

    local function touchHandle(eventType, x, y)
        if eventType == "began" then
          return self:onTouchBegan(x, y)
        elseif eventType == "ended" then
           self:onTouchEnded(x, y)
        end
     end
    
     self.ui.m_layerTouch:registerScriptTouchHandler(touchHandle)
     self.ui.m_layerTouch:setTouchEnabled(true)
     self.ui.m_layerTouch:setSwallowsTouches(false)
     registerScriptObserver(self, self.onOver, "RaidSystem_Over")
    return true
end

function AtlantisBossRaidBattleDeathTips:onEnter()
    registerScriptObserver(self, self.onAndroidKeyBack, "msg.notify.keyBack.Clicked")
end

function AtlantisBossRaidBattleDeathTips:onExit()
    unregisterScriptObserver(self, "RaidSystem_Over")
    unregisterScriptObserver(self, "msg.notify.keyBack.Clicked")
    if self.map ~= nil then 
        self.map:gotoTile(tonumber(self.x), tonumber(self.y))
    end
end

function AtlantisBossRaidBattleDeathTips:onAndroidKeyBack()
	-- self:call("closeSelf")
end

function AtlantisBossRaidBattleDeathTips:onOver()
    self:call("closeSelf")
end

function AtlantisBossRaidBattleDeathTips:onCloseClick()
    self:call("closeSelf")
end

function AtlantisBossRaidBattleDeathTips:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_layerTouch, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end
function AtlantisBossRaidBattleDeathTips:onTouchEnded(x,y)
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 or  isTouchInside(self.ui.m_layerTouch2, x, y) then 
    	return 
    end
    self:call("closeSelf")
end

return AtlantisBossRaidBattleDeathTips