--NationalWarBuffCell
local NationalWarBuffCell = class("NationalWarBuffCell", function()
    return cc.Layer:create()
end)

NationalWarBuffCell.__index = NationalWarBuffCell

function NationalWarBuffCell:create()
	local view = NationalWarBuffCell.new()
    Drequire("game.NationalWar.NationalWarBuffCell_ui"):create(view)
    if view:initView(level) then
		return view
	end
end

function NationalWarBuffCell:initView()
    self.touchLayer = cc.Layer:create()
	self:addChild(self.touchLayer)
	local function touchHandle(eventType, x, y)
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
			self:onTouchMoved(x, y)
		elseif eventType == "ended" then
			self:onTouchEnded(x, y)
		end
	end
	self.touchLayer:registerScriptTouchHandler(touchHandle)
	self.touchLayer:setTouchEnabled(true)
    self.touchLayer:setSwallowsTouches(true)

    self.name = ""
    self.desc = ""
    
	return true
end

function NationalWarBuffCell:refreshCell(info, idx)
	self.ui.m_iconSpNode:removeAllChildren()
    self:setScale(info.scale)
    local typeSpr = CCLoadSprite:createSprite(info.pic .. ".png")
    CCCommonUtilsForLua:call("setSpriteMaxSize", typeSpr, 90, true)
    self.ui.m_iconSpNode:addChild(typeSpr)
    self.name = info.name
    self.desc = info.desc
end

function NationalWarBuffCell:onTouchBegan(x, y)
	if isTouchInside(self.ui.m_bg, x, y) then
        self.m_touchPoint = ccp(x, y)
        local curView = PopupViewController:call("getCurrentPopupView")
        if curView then
            if self.m_descNode then
                self.m_descNode:removeFromParent()
                self.m_descNode=nil 
            end
            self.m_descNode = CommonItemDescNode:call("create", "", "", false)
            curView:addChild(self.m_descNode)
            local newPos = curView:convertToNodeSpace(cc.p(x, y))
            local winsize = cc.Director:getInstance():getIFWinSize()
            local contentSize = self.m_descNode:getContentSize()
            local posX = newPos.x
            local posY = newPos.y + contentSize.height * 0.5 + 10
            if posX < contentSize.width * 0.5 + 10 then
                posX = contentSize.width * 0.5 + 10
            elseif posX > winsize.width - (contentSize.width * 0.5 + 10) then
                posX = winsize.width - (contentSize.width * 0.5 + 10)
            end
            if posY > winsize.height - (contentSize.height * 0.5 + 10) then
                posY = winsize.height - (contentSize.height * 0.5 + 10)
            end
            self.m_descNode:call("setItemNameAndContent", self.name, self.desc)
            self.m_descNode:setPosition(posX, posY)
            self.m_descNode:setVisible(true)
        end
        return true
    end
	return false
end

function NationalWarBuffCell:onTouchMoved(x, y)
	if ccpSquareDistance(ccp(x, y), self.m_touchPoint) > 100 then
		self.m_descNode:setVisible(false)
	end
end

function NationalWarBuffCell:onTouchEnded(x, y)
	self.m_descNode:setVisible(false)
end

return NationalWarBuffCell