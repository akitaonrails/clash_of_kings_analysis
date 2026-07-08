-- 巨龙S10 指挥气泡
local DragonBattleCommandTipsNode = class("DragonBattleCommandTipsNode", function()
    return cc.Layer:create()
end)

function DragonBattleCommandTipsNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self, "DragonBattleCommandTipsNode.ccbi", 0, nil, true,
    nil)

    self:initNode()
end

function DragonBattleCommandTipsNode:initNode()
    registerTouchHandler(self)
    self:setSwallowsTouches(true)

    self.dbs10Ctrl = require("game.dragonBattle.S10.DragonBattleS10Controller").getInstance()
    self.endTime = 0
    self.note = ""
end

function DragonBattleCommandTipsNode:updateTime()
    if string.isNilOrEmpty(self.note) then
        self:setVisible(false)
    else
        self:setVisible(true)
        local now = LuaController:call("getWorldTime")
        local leftTime = math.max(self.endTime/1000 - now, 0)
        self.ui.m_lblTime:setString(CC_SECTOA(leftTime))
        
    end
end

function DragonBattleCommandTipsNode:onClickTranslate()
	local curLanguage = LocalController:call("getLanguageFileName")
    CCCommonUtilsForLua:call("translateTextByChatCtl", self.info.note, curLanguage, self.info.pointId)
end

function DragonBattleCommandTipsNode:afterTranslate(dict)
    local tbl = dictToLuaTable(dict)
    if self.info and tbl.requestId == self.info.pointId then
        self.ui.m_lblTitle:setString(tbl.translateText)
        self.ui.m_sprTranslate:setVisible(false)
        self.ui.m_layerTouch:setVisible(false)
    end
end

function DragonBattleCommandTipsNode:updateNode(info)
    if atoi(info.pointId) == atoi(self.info.pointId) then
        self.info = info
        self.endTime = atoi(info.cutdown)
        self.ui.m_lblTitle:setString(info.note)
        self.note = info.note
        self:updateTime()
    end
end

function DragonBattleCommandTipsNode:setData(info)
    self.info = info
    self:updateNode(info)
end

function DragonBattleCommandTipsNode:onTouchBegan(x, y)
    self.touchPoint = ccp(x, y)
    if self:isVisible() 
    and self.ui.m_layerTouch:isVisible()
    and isTouchInside(self.ui.m_layerTouch, x, y) then
        -- CCCommonUtilsForLua:call("flyHint", "", "", getLang("45000344"))
        return true
    end
    return false
end

function DragonBattleCommandTipsNode:onTouchMoved(x, y)
    
end

function DragonBattleCommandTipsNode:onTouchEnded(x, y)
    if self:isVisible() 
    and self.ui.m_layerTouch:isVisible()
    and isTouchInside(self.ui.m_layerTouch, x, y) 
    and ccpDistance(self.touchPoint, ccp(x, y)) <= 10  then
       self:onClickTranslate()
    end
end


function DragonBattleCommandTipsNode:onEnter()
	self.entry = scheduleLuaScriptFunc(self, self.updateTime)
    registerScriptObserver(self, self.afterTranslate, "ECG_TRANSLATE_RESULT")
end

function DragonBattleCommandTipsNode:onExit()
	if self.entry then
        unscheduleLuaScriptFunc(self.entry)
        self.entry = nil
    end
    unregisterScriptObserver(self, "ECG_TRANSLATE_RESULT")
end

return DragonBattleCommandTipsNode