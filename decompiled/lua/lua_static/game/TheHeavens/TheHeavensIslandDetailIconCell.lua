local TheHeavensIslandDetailIconCell = class("TheHeavensIslandDetailIconCell",
    function()
        return cc.Layer:create()
    end
)

TheHeavensIslandDetailIconCell.__index = TheHeavensIslandDetailIconCell

function TheHeavensIslandDetailIconCell:create(data, idx, iconSize)
    local ret = TheHeavensIslandDetailIconCell.new()
	utils.getExtendClass( "Template_ui" ):create(ret,"TheHeavensIslandDetailIconCell.ccbi",0,nil,true)
	if ret:initView(data, idx, iconSize) then
		return ret
    end
    return nil
end

function TheHeavensIslandDetailIconCell:initView(data, idx, iconSize)
    self.thCtrl = require("game.TheHeavens.TheHeavensController").getInstance()
    self:initTouchLayer()

    self:setData(data, idx, iconSize)
    return true
end

function TheHeavensIslandDetailIconCell:initTouchLayer()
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

function TheHeavensIslandDetailIconCell:setData(data, idx, iconSize)
    self.m_data = data
    local icon = data.icon or data.cfg.icon
    local showIconState = not string.isNilOrEmpty(icon)
    if showIconState then 
        local sf = CCLoadSprite:call("getSF", icon..".png")
        if sf then
            self.ui.m_icon:setSpriteFrame(sf)
        end
        if not iconSize then iconSize = 75 end
        CCCommonUtilsForLua:call("setSpriteMaxSize", self.ui.m_icon, iconSize, true)
    end
    self.ui.m_icon:setVisible(showIconState)
end

function TheHeavensIslandDetailIconCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_touchNode, x, y) then
        self.m_tp = ccp(x, y)
		self.m_tt = GlobalData:call("getTimeStamp")
        self.touchType = 1
        self:setDesc(true, x,y)
		return true
	end

	return false
end

function TheHeavensIslandDetailIconCell:onTouchMoved(x, y)
    if self.touchType == 1 and ccpSquareDistance(self.m_tp, cc.p(x, y)) > 100 then
        self:setDesc(false)
        self.touchType = nil
    end
end

function TheHeavensIslandDetailIconCell:onTouchEnded(x, y)
    self:setDesc(false, x, y)
    if ccpDistance(self.m_tp, ccp(x, y)) > 10 then return end
    if self.m_tt - GlobalData:call("getTimeStamp") > 0 then return end
end

function TheHeavensIslandDetailIconCell:setDesc(state,x,y)
    local dict = CCDictionary:create()
    dict:setObject(CCBool:create(state), "state")
    if state then
        local name = self.m_data.name or self.m_data.cfg.name
        local desc = self.m_data.desc or self.m_data.cfg.desc
        dict:setObject(CCString:create(name), "name")
        dict:setObject(CCString:create(desc), "desc")
        dict:setObject(CCString:create(x), "x")
        dict:setObject(CCString:create(y), "y")
    end
    CCSafeNotificationCenter:postNotification("MsgTheHeavensShowTouchTip", dict)
end

return TheHeavensIslandDetailIconCell
