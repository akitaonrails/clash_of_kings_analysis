--[[ 
    王者之路一级标签单元格
    2019.2.26   Awen
 ]]
local integrateKingRoadTabCell = class("integrateKingRoadTabCell",
    function()
        return cc.Layer:create()
    end
)
integrateKingRoadTabCell.__index = integrateKingRoadTabCell

function integrateKingRoadTabCell:create(idx)
    local ret = integrateKingRoadTabCell.new()
    Drequire("game.WelfareIntegrate.kingRoad.integrateKingRoadTabCell_ui"):create(ret)
    ret:initView()
    return ret
end

function integrateKingRoadTabCell:initView(  )
    registerTouchHandler(self)
    self:setTouchEnabled(true)
    self:setSwallowsTouches(false)
end

function integrateKingRoadTabCell:refreshCell(info, idx)
    -- dump(info, "integrateKingRoadTabCell:refreshCell is: ")
    self.v_index = idx
    self.v_lock = info.lock
    self.controller = info.controller 
    local _tip = info.tip 
    self.ui.m_lock:setVisible(self.v_lock)
    self.ui.m_label:setString(getLang(151132, idx + 1))    -- 151132=第{0}天

    self.ui.m_nodeTip:setVisible(false)
    if (not self.v_lock) and _tip > 0 then
        self.ui.m_nodeTip:setVisible(true)
        self.ui.m_tipCount:setString(_tip)
    end

    if info.isSelected ~= nil then
        self:setState(info.isSelected)     
       
    end




end

function integrateKingRoadTabCell:setState( isSelect )
    self.ui.m_bgNormal:setVisible(not isSelect)
    self.ui.m_bgSelect:setVisible(isSelect)
    if isSelect then
        self.ui.m_label:setColor(cc.c3b(255,255,255))
    else
        self.ui.m_label:setColor(cc.c3b(147,147,147))
    end
end

function integrateKingRoadTabCell:updateState( data )
    if data then
        local _index = tolua.cast(data,"CCInteger"):getValue()
        Dprint("integrateKingRoadTabCell:update", _index, self.v_index)
        self:setState(_index == self.v_index)
    end
end

function integrateKingRoadTabCell:updateTipCount( data )
    if data then
        local _index = tolua.cast(data,"CCInteger"):getValue()
        Dprint("integrateKingRoadTabCell:update", _index, self.v_index)
        if _index == self.v_index then
            local _controller =  self.controller ~= nil and  self.controller or require("game.WelfareIntegrate.kingRoad.KingRoadController").getInstance()
            local _count = _controller:getTipsCountByDay(self.v_index + 1)
            if _count > 0 then
                self.ui.m_nodeTip:setVisible(true)
                self.ui.m_tipCount:setString(_count)
            else
                self.ui.m_nodeTip:setVisible(false)
            end
        end
    end
end

function integrateKingRoadTabCell:onEnter(  )
    Dprint("integrateKingRoadTabCell:onEnter")
    registerScriptObserver(self, self.updateState, "integrateKingRoadTabCell:updateState")
    registerScriptObserver(self, self.updateTipCount, "integrateKingRoadTabCell:updateTipCount")
   
    
end

function integrateKingRoadTabCell:onExit()
    unregisterScriptObserver(self, "integrateKingRoadTabCell:updateState")
    unregisterScriptObserver(self, "integrateKingRoadTabCell:updateTipCount")

end

function integrateKingRoadTabCell:onTouchBegan(x, y)
    Dprint("integrateKingRoadTabCell:onTouchBegan")
    if self.v_lock then
        return false
    end

    self.touchx = x
    self.touchy = y
    return touchInside(self.ui.m_bgNormal, x, y)
end

function integrateKingRoadTabCell:onTouchMoved(x, y)
end

function integrateKingRoadTabCell:onTouchEnded(x, y)
    Dprint("integrateKingRoadTabCell:onTouchEnded", ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)))
    if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) < 50 then
        CCSafeNotificationCenter:postNotification("integrateKingRoadTabCell:updateState",CCInteger:create(self.v_index))
        if self.controller then
            self.controller:refreshTabData(self.v_index+1)
            CCSafeNotificationCenter:postNotification("MergeServerPrepareTaskView:refreshUI",CCInteger:create(self.v_index))

        end
       

    end
end

return integrateKingRoadTabCell