local GodGiftChooseCell = class("GodGiftChooseCell", cc.TableViewCell)

function GodGiftChooseCell:create(listNode)
    local cell = GodGiftChooseCell.new(listNode)
    Drequire("game.WelfareIntegrate.godGift.GodGiftChooseCell_ui"):create(cell, 0)
    return cell
end

function GodGiftChooseCell:ctor(listNode)
    self.selectId = -1
    self.listNode = listNode

    -- registerTouchHandler(self)
    -- self:setTouchEnabled(true)

    local touchLayer = cc.Layer:create()
	self:addChild(touchLayer)

	local function touchHandle( eventType, x, y )
		if eventType == "began" then
			return self:onTouchBegan(x, y)
		elseif eventType == "moved" then
		
		else
			self:onTouchEnded(x, y)
		end
	end
	touchLayer:registerScriptTouchHandler(touchHandle)
	touchLayer:setTouchEnabled(true)
	touchLayer:setSwallowsTouches(false)
end

function GodGiftChooseCell:refreshCell(itemId, selectCb, configColor)
    self.itemId = itemId
    self.selectCb = selectCb

    self.ui.m_itemNode:removeAllChildren()

    LibaoCommonFunc.createDataItemTouchNode(
        {
            itemData = {
                            type = 0,
                            itemId = atoi(itemId),
                        },
            iconNode = self.ui.m_itemNode,
            iconSize = 94,
            beTouch = true,
        }
    )

    local iconBg = self.ui.m_itemNode:getChildByTag(GOODS_BG_TAG)
    if iconBg then
        local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", configColor)
        local spriteframe = CCLoadSprite:call("loadResource", bgPath)
        iconBg:setDisplayFrame(spriteframe)
    end

    self:refreshSelect()
end

function GodGiftChooseCell:refreshSelect()
    if self.selectCb(self.itemId) then
        self.ui.m_selectSp:setVisible(true)
        self.ui.m_selectSp2:setVisible(true)
        self.ui.m_normalSp:setVisible(false)
    else
        self.ui.m_selectSp:setVisible(false)
        self.ui.m_selectSp2:setVisible(false)
        self.ui.m_normalSp:setVisible(true)
    end
end

function GodGiftChooseCell:onEnter()
    registerScriptObserver(self, self.refreshSelect, "GodGift.SelectDone")
end

function GodGiftChooseCell:onExit()
    unregisterScriptObserver(self, "GodGift.SelectDone")
end

function GodGiftChooseCell:onTouchBegan(x, y)
    if isTouchInside(self.listNode, x, y) and isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
end

function GodGiftChooseCell:onTouchEnded(x, y)
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 then return end
    CCSafeNotificationCenter:postNotification("GodGift.Select", CCInteger:create(atoi(self.itemId)))
end

return GodGiftChooseCell