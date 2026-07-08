-- @Author:fenghaibin 
-- @Date: 2021-01-11
-- @Description: COK年货节 自选礼包 node

local SpringGiftFestivalOptionNode = class("SpringGiftFestivalOptionNode", cc.TableViewCell)

function SpringGiftFestivalOptionNode:ctor()
    utils.getExtendClass( "Template_ui" ):create(self,"SpringGiftFestivalOptionNode.ccbi",0,nil,true)
    self:initNode()
end

function SpringGiftFestivalOptionNode:initNode()
    local touchLayer = cc.Layer:create()
    self.ui.m_touchNode:addChild(touchLayer)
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

    self.ui.m_hotSpr:setVisible(false)
    self.ui.m_selectSpr:setVisible(false)
end

function SpringGiftFestivalOptionNode:getMgrIns()
    local mgrIns = self.m_mgrIns
    if not mgrIns then
        mgrIns = require("game.activity.SpringGiftFestival.SpringGiftFestivalMgr").getInstance()
        self.m_mgrIns = mgrIns
    end
    return mgrIns
end


function SpringGiftFestivalOptionNode:refreshNode( info, idx, nodeIdx )
    if table.isNilOrEmpty(info) then
        return
    end
    self.m_cellIdx = idx
    self.m_nodeIdx = nodeIdx
    if not self.selectCb or not self.selectEvent then
        self.selectCb = info.selectCb
        self.selectEvent = info.selectEvent
        self.selectEvent:remove(self.onSelect ,self)
        self.selectEvent:add(self.onSelect ,self)
    end
    self.ui.m_hotSpr:setVisible(info.isHot == '1')

    local curNotShowBoxDetail = true
    if GlobalDataCtr.checkIsGreenServer() then
        curNotShowBoxDetail = false
    end

    local goods_icon = utils.makeGoodsIcon(info.itemId,info.num,nil,{"icon_kuang.png",
    55,1,{cc.c3b(255, 255, 255),14} },{notShowBoxDetail = curNotShowBoxDetail})
    goods_icon.m_nameTxt:setPositionY(goods_icon.m_nameTxt:getPositionY() - 2)
    self.ui.m_iconNode:removeAllChildren()
    self.ui.m_iconNode:addChild(goods_icon)
    self.ui.m_hasGotSignBg:setVisible(false)
    self.m_limitBuy = false
    if info.restrictItemBuyNum and info.restrictNum then
        self.ui.m_limitNum:setString(getLang('9800232', info.restrictItemBuyNum, info.restrictNum))   --9800232=限购：{0}/{1}
        if info.restrictItemBuyNum == info.restrictNum then
            self.ui.m_hasGotSignBg:setVisible(true)
            self.m_limitBuy = true
            if self.selectCb(self.m_cellIdx, self.m_nodeIdx) then
                self.selectEvent:emit({cellIdx = self.m_cellIdx,nodeIdx = self.m_nodeIdx})
            end
        end
    else
        self.ui.m_limitNum:setString('')
    end
    self:onSelect( )
end

function SpringGiftFestivalOptionNode:onSelect( )
    if self.selectCb and self.selectCb(self.m_cellIdx, self.m_nodeIdx) then
        self.ui.m_selectSpr:setVisible( true )
    else
        self.ui.m_selectSpr:setVisible( false )
    end
end

function SpringGiftFestivalOptionNode:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function SpringGiftFestivalOptionNode:onTouchMoved(x, y)
end

function SpringGiftFestivalOptionNode:onTouchEnded( x,y )
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 or self.m_limitBuy then 
    	return 
    end
    local tbl = {
        cellIdx = self.m_cellIdx,
        nodeIdx = self.m_nodeIdx
    }
    self.selectEvent:emit(tbl)
end

function SpringGiftFestivalOptionNode:onEnter( )
    if self.selectEvent then
        self.selectEvent:add(self.onSelect ,self)
    end
end

function SpringGiftFestivalOptionNode:onExit( )
    if self.selectEvent then
        self.selectEvent:remove(self.onSelect ,self)
    end
end

return SpringGiftFestivalOptionNode