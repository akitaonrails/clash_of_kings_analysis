-- @Author:fenghaibin 
-- @Date: 2020-11-20
-- @Description: 圣诞赠礼 许愿页Cell

local ChristmasGiftBlessCell = class("ChristmasGiftBlessCell", cc.TableViewCell)
function ChristmasGiftBlessCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"ChristmasGiftBlessCell.ccbi",0,nil,true)
    local touchLayer = cc.Layer:create()
    self:addChild(touchLayer)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        	return self:onTouchMoved(x, y)
        else
            self:onTouchEnded(x, y)
        end
    end
    touchLayer:registerScriptTouchHandler(touchHandle)
    touchLayer:setTouchEnabled(true)
    touchLayer:setSwallowsTouches(false)
end

function ChristmasGiftBlessCell:refreshCell( info, idx )
    self.idx = idx
    if not self.selectCb or not self.selectEvent then
        self.selectCb = info.selectCb
        self.selectEvent = info.selectEvent
        self.selectEvent:remove(self.onSelect ,self)
        self.selectEvent:add(self.onSelect ,self)
    end
    local goods_icon = utils.makeGoodsIcon(info.itemData.itemId,info.itemData.itemNum,nil,{"icon_kuang.png",
    90,1,{cc.c3b(255, 255, 255),20} })
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(goods_icon)

    self:onSelect( )
end

function ChristmasGiftBlessCell:onSelect( )
    if self.selectCb and self.selectCb(self.idx) then
        self.ui.m_nodeLight:setVisible( true )
    else
        self.ui.m_nodeLight:setVisible( false )
    end
end

function ChristmasGiftBlessCell:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function ChristmasGiftBlessCell:onTouchMoved(x, y)
end

function ChristmasGiftBlessCell:onTouchEnded( x,y )
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 then 
    	return 
    end
    local tbl = { index = self.idx }
    self.selectEvent:emit(tbl)
end

function ChristmasGiftBlessCell:onCleanup( )
end

function ChristmasGiftBlessCell:onEnter( )
    if self.selectEvent then
        self.selectEvent:add(self.onSelect ,self)
    end
end

function ChristmasGiftBlessCell:onExit( )
    if self.selectEvent then
        self.selectEvent:remove(self.onSelect ,self)
    end
end

return ChristmasGiftBlessCell