local CivilizationCarnivalCell = class("CivilizationCarnivalCell",
	function()
		return cc.Layer:create()
	end
)

function CivilizationCarnivalCell:create(idx)
	local cell = CivilizationCarnivalCell.new()
	Drequire("game.civilization.Carnival.CivilizationCarnivalCell_ui"):create(cell)
	local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return cell:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return cell:onTouchMoved(x, y)  
        else  
            return cell:onTouchEnded(x, y)  
        end
    end
    cell:setTouchEnabled(true)
    cell:registerScriptTouchHandler(onTouch)
    cell:setSwallowsTouches(false)
	self.ccCtrl = require("game.civilization.Carnival.CivilizationCarnivalController").getInstance()
	return cell
end

function CivilizationCarnivalCell:refreshCell(info, idx)
	self.idx = idx
	self.info = info 
	self.ui.m_objName:setString(getLang(self.info.name))
	local icon = CCLoadSprite:call("createSprite",info.icon or "")
	CCCommonUtilsForLua:setSpriteMaxSize(icon, 70, true)
	self.ui.m_iconNode:addChild(icon)
end

function CivilizationCarnivalCell:updateSelectStatus(params)
	local tbl = dictToLuaTable(params)
	if tonumber(tbl.index) == self.idx + 1 then
		self.ui.m_beSelectSpr:setVisible(true)
	else
		self.ui.m_beSelectSpr:setVisible(false)
	end
end

function CivilizationCarnivalCell:onTouchBegan(x, y)
    if isTouchInside(self.ui.m_contentNode, x, y) then
		self.m_touchPoint = ccp(x, y)
		self.ui.m_contentNode:setScale(0.9)
        return true
    end
    return false
end

function CivilizationCarnivalCell:onTouchMoved(x, y)
end

function CivilizationCarnivalCell:onTouchEnded(x, y)
	self.ui.m_contentNode:setScale(1.0)
    if (ccpDistance(self.m_touchPoint, ccp(x, y)) > 10) then return end
    if isTouchInside(self.ui.m_contentNode, x, y) then
		local dict = CCDictionary:create()
		dict:setObject(CCString:create(tostring(self.idx + 1)), "index")
		CCSafeNotificationCenter:postNotification("MsgCivilizationCarnivalSelected", dict)
    end
end

function CivilizationCarnivalCell:onEnter()
	registerScriptObserver(self, self.updateSelectStatus, "MsgCivilizationCarnivalSelected")
end

function CivilizationCarnivalCell:onExit()
	unregisterScriptObserver(self, "MsgCivilizationCarnivalSelected")
end

return CivilizationCarnivalCell