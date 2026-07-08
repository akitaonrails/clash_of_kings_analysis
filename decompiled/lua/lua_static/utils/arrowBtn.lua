-- @Author: tangwen
-- @Desc:   箭头指示当前页
-- @Note:   None

local arrowBtn = class("arrowBtn")
utils.arrowBtn = arrowBtn

function arrowBtn:ctor( btns, itemNum, call_back, initIdx )
    assert(not table.isNilOrEmpty(btns) and #btns == 2,'invalid btns')

    self.m_btns = btns
    self.m_itemNum = itemNum
    self.m_call_back = call_back
    self.m_curShowIndex = initIdx or 1

    btns[1].m_goodday = "goodday"

    for _,v in ipairs(btns) do
        v:addHandleOfControlEvent(handler(self,self.onBtnClick), cc.CONTROL_EVENTTYPE_TOUCH_UP_INSIDE)
    end
    
    self:refreshBtns()
end

function arrowBtn:onBtnClick( pSender )
    if self.m_itemNum < 2 then
        return
    end
    local curShowIndex = self.m_curShowIndex
    local newIndex = math.numInRange(curShowIndex + (pSender == self.m_btns[1] and -1 or 1),1,self.m_itemNum)
    if curShowIndex == newIndex then
        return
    end
    self.m_curShowIndex = newIndex
    self:refreshBtns()
    if self.m_call_back then
        self.m_call_back(newIndex)
    end
end

function arrowBtn:refreshBtns(  )
    local curIdx = self.m_curShowIndex
    local morethan1 = self.m_itemNum > 1
    self.m_btns[1]:setVisible( morethan1 and curIdx ~= 1 )
    self.m_btns[2]:setVisible( morethan1 and curIdx ~= self.m_itemNum )
end

function arrowBtn:recall_last(  )
    local idx = self.m_curShowIndex
    if self.m_call_back then
        self.m_call_back(idx)
    end
end

return arrowBtn