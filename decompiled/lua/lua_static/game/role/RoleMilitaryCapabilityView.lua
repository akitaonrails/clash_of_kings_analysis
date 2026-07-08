local RoleMilitaryCapabilityView =class("RoleMilitaryCapa",function()
    return PopupBaseView:create()
end)

function RoleMilitaryCapabilityView.create(uid)
    local view = RoleMilitaryCapabilityView.new()
    Drequire("game.role.RoleMilitaryCapabilityView_ui"):create(view, 0)
    if view:initView(uid) then
        return view
    end
end

function RoleMilitaryCapabilityView:initView(uid)

    local function onTouch(eventType,x,y)
        if eventType == "began" then 
            return self:onTouchBegan(x,y)
        elseif eventType == "moved" then
            return self:onTouchMoved(x,y)
        else
            return self:onTouchEnded(x,y)
        end
    end
    self.m_uid = uid
    self.ui.m_touchLayer:setTouchEnabled(true)
    self.ui.m_touchLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_touchLayer:setSwallowsTouches(true)

    --xml读进来排个序，然后遍历一下把这两个表按顺序插满就ok
    self.sourceData ={}
    self.recodeData ={}
    self.showData ={}
    local xmldata = CCCommonUtilsForLua:getGroupByKey("role_military_capability")
    local xmlTable = {}
    for _,v in pairs(xmldata or {}) do
        table.insert(xmlTable, v)
    end
    table.sort(xmlTable, function(a, b)
        return atoi(a.id) < atoi(b.id)
    end)

    for _,v in ipairs(xmlTable) do
        table.insert(self.sourceData,{dailog = v.des, type2 = v.id,})
        table.insert(self.recodeData,{dailog =v.title,type1 =v.id, open = 0})
    end
    
    for _,v in ipairs(self.recodeData) do
        table.insert(self.showData, v)
    end



    self.ui:setTableViewDataSource("m_pTableView23", self.showData)
    
    self.ui.m_titleText:setString(getLang("4502019"))

    return true
end

function RoleMilitaryCapabilityView:refreshView(id, open)
    local height = self:getTotalCellHeight()
    self.showData ={}
    local tempK = nil
    for k=1, #self.recodeData do
        local vRecord = self.recodeData[k]
        vRecord.open = 0
        if vRecord.type1 == id and open == 1 then
            tempK = k
            vRecord.open = 1
            local vSource = self.sourceData[k]
            table.insert(self.showData, vRecord)
            table.insert(self.showData, vSource)
        else
            table.insert(self.showData, vRecord)
        end
    end
    local offset = self.ui.m_pTableView23:getContentOffset()
    self.ui:setTableViewDataSource("m_pTableView23", self.showData)
    local height2 = self:getTotalCellHeight()
    offset.y = offset.y - (height2 - height)
    self.ui.m_pTableView23:setContentOffset(offset)
end

function RoleMilitaryCapabilityView:getTotalCellHeight()
    local height = 0
    if self.showData then
        for k=1, #self.showData do
            if self.showData[k].m_cellHeight then
                height = height + self.showData[k].m_cellHeight
            end
        end
    end
    return height
end

function RoleMilitaryCapabilityView:onTouchBegan(x, y)
    self.touchType = nil
    if not touchInside(self.ui.m_touchLayer, x, y) then
        self.touchType = 1
    end
    return true
end

function RoleMilitaryCapabilityView:onTouchMoved(x, y)

end

function RoleMilitaryCapabilityView:onTouchEnded(x, y)
    if self.touchType == 1 and touchInside(self.ui.m_touchLayer, x, y)==false then
        PopupViewController:call("removeLastPopupView")
    end
end

function RoleMilitaryCapabilityView:tableCellTouched(tab, cell)
     --实现打开逻辑的同时顺便改变箭头方向
    if cell.info.open == 1 then
        self:refreshView(cell.info.type1, 0)
    elseif cell.info.open == 0 then
        --打开一个词条的状态
        self:refreshView(cell.info.type1, 1)
    end
end

function RoleMilitaryCapabilityView:getContentHeight(str)
    testText =cc.LabelTTF:create("","Helvetica",18)
    testText:setHorizontalAlignment(cc.TEXT_ALIGNMENT_LEFT)
    testText:setVerticalAlignment(cc.VERTICAL_TEXT_ALIGNMENT_TOP)
    testText:setDimensions(cc.size(500,0))
    testText:setAnchorPoint(ccp(0,1))
    testText:setString(getLang(str))
    return testText:getContentSize().height
end

function RoleMilitaryCapabilityView:cellSizeForTable(table,idx)
    if idx >= #self.showData then
        return 0,0
    end
    local str =self.showData[idx+1].dailog
    
    
    local height = self:getContentHeight(str)

    if str == "114069" then
        dump(str, "ssssss")
    end
    local msgHeight =height +40
    self.showData[idx+1].m_cellHeight = msgHeight

    return 640,msgHeight
end

return RoleMilitaryCapabilityView