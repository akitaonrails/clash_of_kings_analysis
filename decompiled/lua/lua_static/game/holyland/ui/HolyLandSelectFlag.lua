HolyLandSelectFlag = class("HolyLandSelectFlag", PopupBaseView)

local flagCount = 8
local itemCountInRow = 4

function HolyLandSelectFlag:create(selected, selectedCB)
    local view = HolyLandSelectFlag.new()
    Drequire("game.holyland.ui.HolyLandSelectFlag_ui"):create(view, 0)
    view:initNode(selected, selectedCB)
    return view
end

function HolyLandSelectFlag:initNode(selectedIndex, selectedCB)
    self.ui.m_titleLabel:setString(getLang("53107925"))
    CCCommonUtilsForLua:call("setButtonTitle", self.ui.m_confirmBtn, getLang("confirm"))

    self.lastSelectedIndex = 0
    self.selectedCB = selectedCB
    
    self:createTouchLayer()
    self:createFlags()
    self:setFlagSelected(selectedIndex)

    local lordData = HolyLandController:getInstance():getLordData().user
    self.ui.m_confirmBtn:setEnabled(lordData.kingdomGroup < 2)
end

function HolyLandSelectFlag:exitWithSelectedId(selectedId)
    if self.selectedCB then
        self.selectedCB(selectedId)
    end
    self:closeSelf()
end

function HolyLandSelectFlag:createTouchLayer()
    local pressPoint = nil
    local function touchHandle( eventType, x, y )
		if eventType == "began" then
            if isTouchInside(self.ui.m_pTableViewNode, x, y) then
                pressPoint = ccp(x, y)
                return true
            end
		elseif eventType == "ended" then
            if pressPoint and ccpDistance(ccp(x, y), pressPoint) < 10 then
                for i=1,flagCount do
                    local flag = self.ui.m_pTableViewNode:getChildByTag(i)
                    if isTouchInside(flag.frame, x, y) then
                        self:setFlagSelected(i)
                        return
                    end
                end
            end
		end
        return false
    end
    self.ui.m_pTableViewNode:registerScriptTouchHandler(touchHandle)
    self.ui.m_pTableViewNode:setTouchEnabled(true)
    self.ui.m_pTableViewNode:setSwallowsTouches(false)
end

function HolyLandSelectFlag:onCloseButtonClick()
    self:exitWithSelectedId(-1)
end

function HolyLandSelectFlag:onConfirmClicked()
    self:exitWithSelectedId(self.lastSelectedIndex)
end

function HolyLandSelectFlag:createFlags()
    local xAdjust = 72
    local yAdjust = 425
    local xSpan = 125
    local ySpan = 125
    for i=1,flagCount do
        local row = math.floor((i - 1) / itemCountInRow)
        local col = (i - 1) % itemCountInRow
        local node = cc.Node:create()
        node:setTag(i)
        node:setScale(0.6)
        node:setPosition(xSpan * col + xAdjust, -ySpan * row + yAdjust)
        local frame = CCLoadSprite:createSprite("Common666_BG_xuanzhongguang_da.png")
        frame:setVisible(false)
        frame:setScale(1.6)
        local flag = CCLoadSprite:createSprite(string.format("paihangbang_qizhi%d.png", i))
        node:addChild(frame)
        node:addChild(flag)
        node.frame = frame
        node.flag = flag
        self.ui.m_pTableViewNode:addChild(node)
    end
end

function HolyLandSelectFlag:setFlagSelected(index)
    if self.lastSelectedIndex == index then
        return
    end
    local node = self.ui.m_pTableViewNode:getChildByTag(index)
    if node then
        node.frame:setVisible(true)
    else
        return
    end

    local lastSelectedNode = self.ui.m_pTableViewNode:getChildByTag(self.lastSelectedIndex)
    if lastSelectedNode then
        lastSelectedNode.frame:setVisible(false)
    end

    self.lastSelectedIndex = index
end

return HolyLandSelectFlag