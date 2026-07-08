-- @Author:fenghaibin 
-- @Date: 2020-03-04
-- @Description: 幸运轮盘奖品选择CELL
local LuckyRouletteChooseCell = class("LuckyRouletteChooseCell", cc.TableViewCell)

function LuckyRouletteChooseCell:ctor()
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

function LuckyRouletteChooseCell:create(selectEvent)
    local cell = LuckyRouletteChooseCell.new()
    cell.selectEvent = selectEvent
    cell.selectEvent:add(function() return cell:onSelect() end ,cell)

    local viewSize = nil
    utils.getExtendClass( "Template_ui" ):create(cell,"LuckyRouletteChooseCell.ccbi",0,viewSize,true)
    if cell:initView() then
    	return cell
    end
end

function LuckyRouletteChooseCell:initView()
    return true
end

function LuckyRouletteChooseCell:refreshCell( info, idx, selectCb)
	self.selectCb = selectCb
	self.idx = idx

	local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil,info.goodsType,info.goodsId)
	local goods_type = item_cp:getRewardType()
	local goods_icon = utils.makeGoodsIcon(info.goodsId,info.goodsNum,goods_type,{"icon_kuang.png",
        94,1,{cc.c3b(255, 255, 255),20} })
	self.m_curIcon = goods_icon
	self.ui.m_iconNode:removeAllChildren()
	self.ui.m_iconNode:addChild(goods_icon)
	self.ui.m_itemDes:setString(item_cp:getName())

	self:onSelect( )
end

function LuckyRouletteChooseCell:onSelect( )
    if self.selectCb(self.idx) then
        self.ui.m_selectedIcon:setVisible( true )
    else
        self.ui.m_selectedIcon:setVisible( false )
    end
end

function LuckyRouletteChooseCell:onCleanup( )
    self.selectEvent:remove(self.onSelect,self)
end

function LuckyRouletteChooseCell:onTouchBegan( x,y )
    if isTouchInside(self.ui.m_touchNode, x, y) then
        self.touchPoint = ccp(x, y)
        return true
    end
    return false
end

function LuckyRouletteChooseCell:onTouchMoved(x, y)

end

function LuckyRouletteChooseCell:onTouchEnded( x,y )
    if ccpDistance(self.touchPoint, ccp(x ,y)) > 10 then 
    	return 
    end
    local tbl = { ["index"] = self.idx, }
    self.selectEvent:emit(tbl)
end

return LuckyRouletteChooseCell