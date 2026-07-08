--[[
    PushSettingView
    消息通知设置界面-Lua版 & 优化
]]

local PushSettingView = class("PushSettingView", PopupBaseView)
PushSettingView.__index = PushSettingView

local PushCell = class("PushCell", cc.Layer)


--functions
function PushSettingView:create()
    local view = PushSettingView.new()
    Drequire("game.setting.PushSettingView_ui"):create(view)
    if view:initView() then
        return view
    end
    return nil
end

function PushSettingView:initView()
    -- if (CCCommonUtilsForLua:isFunOpenByKey("push_related_func"))
    -- {
    --     int tipheight = m_pPushTipNode->getContentSize().height;
    --     m_pPushTipNode->setVisible(true);
    --     m_pPushTips->setString(_lang("660599"));
    --     m_listContainer->setContentSize(CCSize(m_listContainer->getContentSize().width, m_listContainer->getContentSize().height+dh-tipheight));
    --     m_listContainer->setPositionY(m_listContainer->getPositionY() - tipheight);
    -- }else {
    --     m_listContainer->setContentSize(CCSize(m_listContainer->getContentSize().width,m_listContainer->getContentSize().height+dh));
    -- }

    self.m_data = {}
    self.m_tabView = cc.TableView:create(self.ui.m_listContainer:getContentSize())
    self.m_tabView:setDirection(cc.SCROLLVIEW_DIRECTION_VERTICAL)
    self.m_tabView:setVerticalFillOrder(cc.TABLEVIEW_FILL_TOPDOWN)
    self.m_tabView:setDelegate()
    self.m_tabView:setBounceable(false)
    self.m_tabView:registerScriptHandler(function(tab, idx) return self:tableCellSizeForIndex(tab, idx) end, cc.TABLECELL_SIZE_FOR_INDEX)
    self.m_tabView:registerScriptHandler(function(tab, idx) return self:tableCellAtIndex(tab, idx) end, cc.TABLECELL_SIZE_AT_INDEX)
    self.m_tabView:registerScriptHandler(function(tab) return self:numberOfCellsInTableView(tab) end, cc.NUMBER_OF_CELLS_IN_TABLEVIEW)
    self.ui.m_listContainer:addChild(self.m_tabView)
    self:setDataList()
    
    return true
end

function PushSettingView:onClickBtnBack()
    PopupViewController:call("goBackPopupView")
end

function PushSettingView:onEnter()
    self:call("setTitleName", getLang("101217"))
end

function PushSettingView:onExit()
    
end


function PushSettingView:setDataList()
    self.m_data = {}

    local settingNameMap = {}
    local pushSetting = GlobalData:call("shared"):getProperty("pushSettingVector")
    local newPushOpen = CCCommonUtilsForLua:isFunOpenByKey("new_push")
    for index, setting in ipairs(pushSetting) do
        if setting:getProperty("isSwitchOpen") or not newPushOpen then
            local type = setting:getProperty("type")
            local key = "pushsetting_" .. tostring(type)
            local id = CCCommonUtilsForLua:getPropByIdGroup("pushsetting", key, "id")
            local name = CCCommonUtilsForLua:getPropByIdGroup("pushsetting", key, "name")
            local order = atoi(CCCommonUtilsForLua:getPropByIdGroup("pushsetting", key, "order"))
            if id ~= "" then
                if not settingNameMap[name] then
                    settingNameMap[name] = {
                        name = name,
                        settingArr = {},
                        order = order,
                    }
                end

                if settingNameMap[name].order > order then
                    settingNameMap[name].order = order
                end
                setting.order = order
                table.insert(settingNameMap[name].settingArr, setting)
            end
        end
    end

    for key, value in pairs(settingNameMap) do
        table.sort(value.settingArr, function(a, b)
            if a and b then
                return a.order < b.order
            end
        end)
        table.insert(self.m_data, value)
    end

    table.sort(self.m_data, function(a, b)
        return a.order < b.order
    end)

    self.m_tabView:reloadData()
end

function PushSettingView:numberOfCellsInTableView(table)
    return #self.m_data
end

function PushSettingView:tableCellSizeForIndex(table, idx)
    if idx >= #self.m_data then
        return 0, 0
    end
    
    local count = #(self.m_data[idx+1].settingArr or {})
    
    return 630, 110 + count*100
end


function PushSettingView:tableCellAtIndex(table, idx)
    if idx >= #self.m_data then
        return nil
    end

    local cell = table:dequeueCell()
    local settingType = self.m_data[idx+1]

    if cell then
        cell:setData(settingType)
    else
        cell = PushCell:create(settingType)
    end

    return cell
end



--[[
    PushCell
    消息通知界面-消息类型Cell
]]
function PushCell:create(settingType)
    local view = PushCell.new()
    Drequire("game.setting.PushCell_Lua_ui"):create(view)
    if view:initView(settingType) then
        return view
    end
end

function PushCell:onEnter()

end

function PushCell:onExit()

end

function PushCell:initView(settingType)
    self.m_settingType = settingType
    self.ui.m_tableView:setTouchEnabled(false)
    self:setData(settingType)
    return true
end

function PushCell:setData(settingType)
    self.m_settingType = settingType
    self:refreshView()
end

function PushCell:refreshView()
    local count = #self.m_settingType.settingArr
    self.ui.m_rootNode:setPositionY(110 + count*100)
    local tableSize = self.ui.m_bgSprite:getContentSize()
    self.ui.m_tableView:setViewSize(CCSize(tableSize.width, count*100))
    self.ui.m_tableView:setPositionY(170 - count*100)
    local size = self.ui.m_bgSprite:getContentSize()
    self.ui.m_bgSprite:setContentSize(CCSize(size.width, 80 + count*100))
    self.ui.m_titleLabel:setString(getLang(self.m_settingType.name))
    self.ui:setTableViewDataSource("m_tableView", self.m_settingType.settingArr)
end


return PushSettingView