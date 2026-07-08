
local HonorRoadTabCell = class("HonorRoadTabCell",
function()
    return cc.Layer:create()
end
)
HonorRoadTabCell.__index = HonorRoadTabCell

function HonorRoadTabCell:create(idx)
 local ret = HonorRoadTabCell.new()
 Drequire("game.activity.HonorRoad.HonorRoadTabCell_ui"):create(ret)
 ret:initView()
 return ret
end

function HonorRoadTabCell:initView(  )
 registerTouchHandler(self)
 self:setTouchEnabled(true)
 self:setSwallowsTouches(false)
end

function HonorRoadTabCell:refreshCell(info, idx)
    --dump(info, "HonorRoadTabCell:refreshCell is: ")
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

function HonorRoadTabCell:setState( isSelect )
    self.ui.m_bgNormal:setVisible(not isSelect)
    self.ui.m_bgSelect:setVisible(isSelect)
    if isSelect then
        self.ui.m_label:setColor(cc.c3b(255,255,255))
    else
        self.ui.m_label:setColor(cc.c3b(147,147,147))
    end
end

function HonorRoadTabCell:updateState( data )
 if data then
     local _index = tolua.cast(data,"CCInteger"):getValue()
     Dprint("HonorRoadTabCell:update", _index, self.v_index)
     self:setState(_index == self.v_index)
 end
end

function HonorRoadTabCell:updateTipCount( data )
 if data then
     local _index = tolua.cast(data,"CCInteger"):getValue()
     Dprint("hxqq HonorRoadTabCell:update", _index, self.v_index)
     if _index == self.v_index then
         local _controller =  self.controller ~= nil and  self.controller or require("game.activity.HonorRoad.HonorRoadController").getInstance()
         local _count = _controller:getTipsCountByDay(self.v_index)
         if _count > 0 then
             self.ui.m_nodeTip:setVisible(true)
             self.ui.m_tipCount:setString(_count)
         else
             self.ui.m_nodeTip:setVisible(false)
         end
     end
 end
end

function HonorRoadTabCell:onEnter(  )
    Dprint("HonorRoadTabCell:onEnter")
    registerScriptObserver(self, self.updateState, "HonorRoadTabCell:updateState")
    registerScriptObserver(self, self.updateTipCount, "HonorRoadTabCell:updateTipCount")
end

function HonorRoadTabCell:onExit()
    unregisterScriptObserver(self, "HonorRoadTabCell:updateState")
    unregisterScriptObserver(self, "HonorRoadTabCell:updateTipCount")
end

function HonorRoadTabCell:onTouchBegan(x, y)
    self.touchx = x
    self.touchy = y
    return touchInside(self.ui.m_bgNormal, x, y)
end

function HonorRoadTabCell:onTouchMoved(x, y)
end

function HonorRoadTabCell:onTouchEnded(x, y)
    -- Dprint("HonorRoadTabCell:onTouchEnded", ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)))
    if ccpSquareDistance(cc.p(self.touchx, self.touchy), cc.p(x, y)) < 50 then
        if self.v_lock then
            local idx = self.v_index + 1
            LogController:sendBiEvent("UserBehavior", {type = "HONOR_WAY", btn = "locked_daily_tab_" .. idx})
            return
        end

        SoundController:call("sharedSound"):call("playEffects", SoundName.ui_confirm)
        CCSafeNotificationCenter:postNotification("HonorRoadTabCell:updateState",CCInteger:create(self.v_index))
    end
end

return HonorRoadTabCell