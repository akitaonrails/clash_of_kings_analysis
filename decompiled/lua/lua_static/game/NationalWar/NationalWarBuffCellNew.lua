--NationalWarBuffCellNew
local NationalWarBuffCellNew = class("NationalWarBuffCellNew", function()
    return cc.Layer:create()
end)

NationalWarBuffCellNew.__index = NationalWarBuffCellNew

function NationalWarBuffCellNew:create()
	local view = NationalWarBuffCellNew.new()
    Drequire("game.NationalWar.NationalWarBuffCellNew_ui"):create(view)
    if view:initView(level) then
		return view
	end
end

function NationalWarBuffCellNew:initView()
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
    
	return true
end

function NationalWarBuffCellNew:refreshCell(info, idx)
    self:setScale(info.scale or 1)
    self.name = {}
    self.desc = {}
    for i = 1, 2 do
        local data = info[i]
        self.ui["m_iconSpNode" .. i]:removeAllChildren()
        if data then
            self.ui["m_rwdNode" .. i]:setVisible(true)
            local typeSpr = CCLoadSprite:createSprite(data.pic .. ".png")
            CCCommonUtilsForLua:call("setSpriteMaxSize", typeSpr, 90, true)
            self.ui["m_iconSpNode" .. i]:addChild(typeSpr)
            if data.value > 0 then
                if data.type ~= 5 then
                    self.ui["m_lblReward" .. i]:setString(tostring(data.value) .. "%")
                else
                    self.ui["m_lblReward" .. i]:setString(tostring(data.value))
                end 
            else
                self.ui["m_lblReward" .. i]:setString("0")
            end
            
            self.name[i] = data.name
            self.desc[i] = data.desc
        else
            self.ui["m_rwdNode" .. i]:setVisible(false)
        end
    end
end

function NationalWarBuffCellNew:onTouchBegan(x, y)
    for i = 1, 2 do
        if isTouchInside(self.ui["m_bg" .. i], x, y) and self.ui["m_rwdNode" .. i]:isVisible() then
            self.m_touchPoint = ccp(x, y)
            self:createInfoNode(i)
            return true
        end
    end
	return false
end

function NationalWarBuffCellNew:createInfoNode(index)
    local curView = PopupViewController:call("getCurrentPopupView")
    if curView then
        if self.m_descNode then
            self.m_descNode:removeFromParent()
            self.m_descNode=nil 
        end
        self.m_descNode = CommonItemDescNode:call("create", "", "", false)
        curView:addChild(self.m_descNode)
        local newPos = curView:convertToNodeSpace(self.m_touchPoint)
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
        self.m_descNode:call("setItemNameAndContent", self.name[index], self.desc[index])
        self.m_descNode:setPosition(posX, posY)
        self.m_descNode:setVisible(true)
    end
end

function NationalWarBuffCellNew:onTouchMoved(x, y)
	if ccpSquareDistance(ccp(x, y), self.m_touchPoint) > 100 then
		self.m_descNode:setVisible(false)
	end
end

function NationalWarBuffCellNew:onTouchEnded(x, y)
	self.m_descNode:setVisible(false)
end

return NationalWarBuffCellNew