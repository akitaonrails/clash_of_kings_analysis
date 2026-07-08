-- 竞猜主分页tab 
local QuizBetMainTabCell = class("QuizBetMainTabCell", function()
    return cc.Layer:create()
end)

function QuizBetMainTabCell:ctor()
    utils.getExtendClass( "Template_ui" ):create(self, "QuizBetMainTabCell.ccbi", 0, nil, true,
    nil)
    self:initNode()
end

function QuizBetMainTabCell:initNode()
    registerTouchHandler(self)
    self:setSwallowsTouches(false)
end

function QuizBetMainTabCell:refreshCell( info, idx )
    self.type = info.type
    self.idx = idx
    self.ui.m_sprBg1:setVisible(info.isChoosed)
    self.ui.m_sprBg2:setVisible(not info.isChoosed)
    self.ui.m_lblDes:setString(info.dialog)
    local lbColor = info.isChoosed and cc.c3b(255, 220, 166) or cc.c3b(255, 255, 255)
    self.ui.m_lblDes:setColor(lbColor)
    self.canTouch = not info.isChoosed
    self.isOpenBet = info.isOpenBet
end

function QuizBetMainTabCell:onTouchBegan(x, y)
    self.m_isMove = false
    self.m_touchPos = ccp(x, y)
    if touchInside(self.ui.m_sprBg1, x, y) then
        self:setScale(0.95)
        return true
    end
    return false
end

function QuizBetMainTabCell:onTouchMoved(x, y)
    if isTouchInside(self.ui.m_sprBg1, x, y) then
		local dis = math.abs(self.m_touchPos.x - x)
		if dis > 10 then
    		self.m_isMove = true
    	end
    end
end

function QuizBetMainTabCell:onTouchEnded(x, y)
    self:setScale(1.0)
    if not self.isOpenBet then
        CCCommonUtilsForLua:call("flyHint", "", "", getLang("683478"))
        return
    end
    if self.canTouch and isTouchInside(self.ui.m_sprBg1, x, y) 
    and not self.m_isMove then
        gNotifierCenter:trigger("MsgQuizBetMainTabCellSelected", self.idx+1)    
    end
end

return QuizBetMainTabCell