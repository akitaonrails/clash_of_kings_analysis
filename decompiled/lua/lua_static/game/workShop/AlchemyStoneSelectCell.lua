local AlchemyStoneSelectCell = class("AlchemyStoneSelectCell",function ()
    return CCTableViewCell:new()
end)

local column = 5

function AlchemyStoneSelectCell:create()
    local cell = AlchemyStoneSelectCell.new()
    Drequire("game.workShop.AlchemyStoneSelectCell_ui"):create(cell)
    cell:initCell()
    return cell
end

function AlchemyStoneSelectCell:initCell()
    local function TouchEvent(eventType,x,y)
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(TouchEvent)
    self.ui.m_touchLayer:setSwallowsTouches(true)
end

function AlchemyStoneSelectCell:refreshCell(info,idx)
    self.speToolId = tonumber(info.speToolId) or 0
    self.releaseCount = info.releaseCount
    self.cellData = info.cellData
    local cellNum = #self.cellData
    for i=1,column do
        if i <= cellNum then
            self.ui["m_pNode"..i]:setVisible(true)
        else
            self.ui["m_pNode"..i]:setVisible(false)
        end
    end
    for i=1,cellNum do
        local id = self.cellData[i].id
        local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(id))
        local num = tinfo ~= nil and tinfo:call("getCNT") or 0
        self.ui["m_numLabel"..i]:setString(CC_ITOA_K(num))
        CCCommonUtilsForLua:call("createGoodsIcon", tonumber(id), self.ui["m_iconNode"..i], CCSizeMake(80, 80))
    end
    self.ui.m_selectNode:setVisible(false)
end

function AlchemyStoneSelectCell:onTouchBegan(x,y)
    self.onTouchIndex = -1
    for i=1,column do
        if isTouchInside(self.ui["m_touchNode"..i],x,y) then
            self.onTouchIndex = i
            return true
        end        
    end    
end

function AlchemyStoneSelectCell:onTouchMoved(x,y)

end

function AlchemyStoneSelectCell:onTouchEnded(x,y)
    dump(self.onTouchIndex,"hxq self.onTouchIndex is ")
    if self.onTouchIndex > 0 then
        for i=1,column do
            if isTouchInside(self.ui["m_touchNode"..i],x,y) and self.onTouchIndex == i then
                self:onClickNodeByIndex(i)               
            end        
        end
    end
end

function AlchemyStoneSelectCell:onClickNodeByIndex(index)
    self.lock = false
    if self.selectIndex and self.selectIndex == index then
        self.ui.m_selectNode:setVisible(false)
        self.ui["m_markSpr"..index]:setVisible(false)        
        return
    end
    if self.selectIndex then
        self.ui["m_markSpr"..self.selectIndex]:setVisible(false)
    end
    self.selectIndex = index
    self.ui.m_selectNode:setVisible(true)
    self.ui["m_markSpr"..self.selectIndex]:setVisible(true)
    self.ui.m_arrowSpr:setPositionX(self.ui["m_pNode"..index]:getPositionX())
    local id = self.cellData[index].id
    self.selectId = id    
    local tinfo = ToolController:call("getToolInfoByIdForLua", tonumber(id))    
    if tinfo then
        local name = tinfo:call("getName")
        self.ui.m_nameLabel:setString(name)
        local desc = tinfo:getProperty("des")
        self.ui.m_riskLabel:setString(getLang(desc))
        local num = tinfo:call("getCNT")
        if self.speToolId == id then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("190241")) -- 190241=收回
        elseif num > 0 then
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("111525")) -- 111525=放置
        else
            self.lock = true
            CCCommonUtilsForLua:setButtonTitle(self.ui.m_btn, getLang("550008")) -- 550008=获取
        end
    end    
end

function AlchemyStoneSelectCell:onClickBtn()
    if self.speToolId == self.selectId then        
        CCSafeNotificationCenter:postNotification("msg.AlchemyHouseView.updateSpeToolId")
    elseif self.lock then
        local ItemGetMethodView = Drequire("game.CommonPopup.ItemGetMethodView")
        PopupViewController:call("addPopupView", ItemGetMethodView:create(self.selectId))
    else
        CCSafeNotificationCenter:postNotification("msg.AlchemyHouseView.updateSpeToolId",CCString:create(self.selectId))
    end    
end

return AlchemyStoneSelectCell