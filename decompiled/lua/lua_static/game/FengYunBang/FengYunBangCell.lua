--[[
    FengYunBangCell
    风云榜界面-Cell
]]

local FengYunBangCell = class("FengYunBangCell", cc.Layer)

function FengYunBangCell:create()
    local view = FengYunBangCell.new()
    Drequire("game.FengYunBang.FengYunBangCell_ui"):create(view)
    if view:initView() then
        return view
    end
    return false
end

function FengYunBangCell:initView()
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self:setTouchEnabled(true)
    self:registerScriptTouchHandler(onTouch)
    self:setSwallowsTouches(false)
    return true
end

function FengYunBangCell:onEnter()
    if self.cellData and self.cellData.notification then
        registerScriptObserver(self, self.updateRedPoint, self.cellData.notification)
    end
    self:resetScheduler()
end

function FengYunBangCell:onExit()
    if self.cellData and self.cellData.notification then
        unregisterScriptObserver(self, self.cellData.notification)
    end
    self:removeScheduler()
end

function FengYunBangCell:refreshCell(cellInfo, idx)
    if self.cellData and self.cellData.notification then
        unregisterScriptObserver(self, self.cellData.notification)
    end

    self.cellData = cellInfo

    if self.cellData then
        self.ui.m_name:setString(getLang(self.cellData.name))

        if self.cellData.icon then
            self.ui.m_bgSprite:setSpriteFrame(CCLoadSprite:call("loadResource", self.cellData.icon))
        end

        if self.cellData.notification then
            registerScriptObserver(self, self.updateRedPoint, self.cellData.notification)
        end

        if self.cellData.getData then
            self.cellData:getData()
        end
    end
end

function FengYunBangCell:resetScheduler()
    self.ui.m_timeRoot:setVisible(false)
    self:removeScheduler()

    if self.cellData and self.cellData.getEndTime then
        self:onEnterFrame()
        self.entry = cc.Director:getInstance():getScheduler():scheduleScriptFunc(function() self:onEnterFrame() end, 1, false)
    end
end

function FengYunBangCell:removeScheduler()
    if self.entry then
        cc.Director:getInstance():getScheduler():unscheduleScriptEntry(self.entry)
        self.entry = nil
    end
end

function FengYunBangCell:onEnterFrame()
    if self.cellData and self.cellData.getEndTime then
        local leftTime = self.cellData.getEndTime() - getTimeStamp()
        if leftTime > 0 then
            -- 52228094=排名奖励结算倒计时:{0}
            self.ui.m_timeRoot:setVisible(true)
            self.ui.m_time:setString(getLang("52228094", format_time(leftTime)))
        else
            self.ui.m_timeRoot:setVisible(false)
            self:removeScheduler()
        end
    else
        self.ui.m_timeRoot:setVisible(false)
        self:removeScheduler()
    end
end

function FengYunBangCell:onClickEnter()
    if self.cellData and self.cellData.callback then
        self.cellData.callback()
    end
end

function FengYunBangCell:updateRedPoint()
    if self.cellData and self.cellData.getRedPoint then
        local redPointCnt = self.cellData.getRedPoint()
        if redPointCnt > 0 then
            self.ui.m_tipsRoot:setVisible(true)
            self.ui.m_tipsCount:setString(tostring(redPointCnt))
        else
            self.ui.m_tipsRoot:setVisible(false)
        end
    end
end

function FengYunBangCell:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if touchInside(self.ui.m_layer, x, y) and touchInside(self.cellData.tableView, x, y) then
        return true
    end

    return false
end

function FengYunBangCell:onTouchMoved(x, y)

end

function FengYunBangCell:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end

    if touchInside(self.ui.m_layer, x, y) then
        -- 点击区域
        self:onClickEnter()
    end
end

return FengYunBangCell
