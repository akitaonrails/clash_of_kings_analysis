local MonthMainCell = class("MonthMainCell",
    function()
        return cc.Layer:create()
    end
)
MonthMainCell.__index = MonthMainCell

function MonthMainCell:create(data)
    local ret = MonthMainCell.new()
    Drequire("game.ThemeMonth.MonthMainCell_ui"):create(ret)

    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return ret:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return ret:onTouchMoved(x, y)  
        else  
            return ret:onTouchEnded(x, y)  
        end
    end
    ret:setTouchEnabled(true)
    ret:registerScriptTouchHandler(onTouch)
    ret:setSwallowsTouches(false)

    return ret
end

function MonthMainCell:refreshCell(info , idx)
	-- dump(info,"MonthMainCell:refreshCell+++")
	if not info then 
		return
	end

    self.m_curIdx = idx
    self.m_curInfo = info
    local rightFlag = idx % 2 ~= 0
    self:toggleRight(rightFlag)
	
    local uiArr = self.m_uiArr
    uiArr[2]:setString(getLang(info.act_name))

    local bg_name = ThemeMonthControllerInst:getActBg(info.act_name)
    if bg_name then
        local picFrame = CCLoadSprite:call("getSF", bg_name..".png")
        if picFrame then
            uiArr[1]:setSpriteFrame(picFrame)
        end
    end
end

function MonthMainCell:toggleRight( isRight )
    self.m_isRight = isRight
    local ui_idx = isRight and 1 or 2
    if not self.m_uiArrs then
        self.m_uiArrs = {{},{}}
        local uinames = {   {"m_bg1","m_txt1","m_item1","m_node1","m_touch1"},
                            {"m_bg2","m_txt2","m_item2","m_node2","m_touch2"}}
        for i,v in ipairs(uinames) do
            for _,v1 in ipairs(v) do
                table.insert(self.m_uiArrs[i],self.ui[v1])
            end
        end
    end

    assert(self.m_uiArrs[1][4])
    assert(self.m_uiArrs[2][4])
    self.m_uiArrs[1][4]:setVisible(isRight)
    self.m_uiArrs[2][4]:setVisible(not isRight)
    self.m_uiArr = self.m_uiArrs[ui_idx]
end

function MonthMainCell:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)

    if (isTouchInside(self.m_uiArr[5], x, y)) then 
        self.m_touchType = 1
        return true
    end

    return false
end

function MonthMainCell:onTouchMoved(x, y)
end

function MonthMainCell:onTouchEnded(x, y)

    local dis = 10
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) < dis) then
        if self.m_touchType == 1 then
            -- cclog("touch cell of %s",self.m_curIdx)
            ThemeMonthControllerInst:handleTouchAct(self.m_curInfo,self.m_curIdx)
        end
    end
end

function MonthMainCell:onEnter()
    self.ui.m_touch1:setTouchEnabled(true)
    self.ui.m_touch2:setTouchEnabled(true)
end

function MonthMainCell:onExit()
    self.ui.m_touch1:setTouchEnabled(false)
    self.ui.m_touch2:setTouchEnabled(false)
end


return MonthMainCell