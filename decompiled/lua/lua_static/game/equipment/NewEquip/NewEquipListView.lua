NewEquipListView = class("NewEquipListView", function() return PopupBaseView:call("create") end)
NewEquipListView.__index = NewEquipListView

-- 0 = 武器
-- 1 = 头盔
-- 2 = 衣服（万能装备）
-- 3 = 裤子
-- 4 = 鞋子
-- 5 = 戒指
-- 6 = 套装（龙晶）
local equipLabelHeight = 22
local equipCellHeight = 250
local equipCellWidth = 640
local addCellMax = 7

function NewEquipListView:create(equipType, universalLevel)
    local ret = NewEquipListView.new()
    Drequire("game.equipment.NewEquip.NewEquipListView_ui"):create(ret, 1)
    if ret:initView(equipType, universalLevel) == false then
        return nil
    end
    return ret
end

function NewEquipListView:initView(equipType, universalLevel)
    local function touchHandle( eventType, x, y )
        if eventType == "began" then
            return self:onTouchBegan(x, y)
        elseif eventType == "moved" then
        else
            self:onTouchEnded(x, y)
        end
    end
    self:registerScriptTouchHandler(touchHandle)
    self:setTouchEnabled(true)

    self.ui.m_titleLabel:setString(getLang("119012"))
    self.m_data = {}

    local curguideid = ""
    if tostring(curguideid) == "3110500" or tostring(curguideid) == "3110600" then
        self.m_data = EquipmentController:getEquipGuideData()
        self:createLabelNum(self.m_data)
        self.ui:setTableViewDataSource("m_listTableView", self.m_data)
    else
        if tonumber(equipType) >= 0 and tonumber(equipType) <= 5 then
            self.m_data = EquipmentController:getEquipXmlDataByType(equipType)
            if CCCommonUtilsForLua:isFunOpenByKey("new_equip_list_v1") then
                local function sortEquip(a, b)
                    if a and b then
                        if a.superior == b.superior then
                            if atoi(a.level) == atoi(b.level) then
                                if a.universal == b.universal then
                                    return false
                                else
                                    if a.universal == "1" then
                                        return true
                                    elseif b.universal == "1" then
                                        return false
                                    else
                                        return false
                                    end
                                end
                            else
                                return atoi(a.level) > atoi(b.level)
                            end
                        else
                            if a.superior == "1" then
                                return true
                            elseif b.superior == "1" then
                                return false
                            else
                                return false
                            end
                        end
                    end
                    return false
                end

                table.sort(self.m_data, sortEquip)
            end
            self:createLabelNum(self.m_data)
            -- dump(self.m_data, "~~~~~~~~self.m_data~~~~~~~~")
            self.ui:setTableViewDataSource("m_listTableView", self.m_data)

            -- 定位到指定等级的万能装备
            if universalLevel then
                local cellIndex = 0 -- 需要定位到哪个cell，索引从0开始计数
                for index, value in ipairs(self.m_data) do
                    if value.universal == "1" and universalLevel == atoi(value.level) then
                        cellIndex = index - 1
                        break
                    end
                end

                local function getOffsetY()
                    local locationIndex = 1             -- 需要将cellIndex放到可视区域的第几个，从1开始
                    local cellHeight = 250              -- 单个cell的高度
                    local cellCount = #self.m_data      -- cell的总数
                    local tableTotalHeight = 250 * cellCount
                    local viewHeight = self.ui.m_listTableView:getViewSize().height -- 可视区域的高度
                    local cellCountShown = viewHeight/cellHeight    -- 可视区域内可显示的cell的数量
                    if tableTotalHeight > viewHeight then
                        return -(cellCount - (cellIndex + cellCountShown - locationIndex + 1)) * cellHeight
                    else
                        return viewHeight - tableTotalHeight
                    end
                end

                local offsetY = getOffsetY()
                self.ui.m_listTableView:setContentOffset(ccp(0, offsetY))
            end
        end
    end

    return true;
end

function NewEquipListView:onTouchBegan(x, y)
    return true
end
function NewEquipListView:onTouchEnded(x, y)
end

function NewEquipListView:onEnter()
    -- registerScriptObserver(self, self.getDataBack, "Civilization_Info_Refresh")
    UIComponent:call("showPopupView", 1)
    self.ui.m_listTableView:setTouchEnabled(true)
    
end

function NewEquipListView:onExit()
    -- unregisterScriptObserver(self, "Civilization_Info_Refresh")
    self.ui.m_listTableView:setTouchEnabled(false)
end

function NewEquipListView:getGuideNode( _key )
    if _key == "FR2_1" then
        return self.ui.m_guideNode
    end
    return nil
end

function NewEquipListView:onHelpBtnClick(  )
    LuaController:call("showFAQ","45202")
end

function NewEquipListView:createLabelNum( data )
    for k,v in pairs(data) do
        local labelNum = 0
        if v.show1 then
            labelNum = labelNum + 1
        end
        if v.show2 then
            labelNum = labelNum + 1
        end
        if v.show3 then
            labelNum = labelNum + 1
        end
        if v.show4 then
            labelNum = labelNum + 1
        end
        if v.show5 then
            labelNum = labelNum + 1
        end
        if v.show6 then
            labelNum = labelNum + 1
        end
        if v.show3 then
            labelNum = labelNum + 1
        end
        if v.ran_num then
            labelNum = labelNum + tonumber(v.ran_num)
        end
        v.labelNum = labelNum
    end
end

function NewEquipListView:cellSizeForTable(tab, idx)
    if self.m_data and self.m_data[idx + 1] then
        local addCellNum = tonumber(self.m_data[idx + 1].labelNum)
        if addCellNum > addCellMax then
            local tempHight = equipCellHeight + equipLabelHeight * (addCellNum - addCellMax)
            return equipCellWidth , tempHight
        end
        return equipCellWidth ,equipCellHeight
    end
    return equipCellWidth ,equipCellHeight
end
return NewEquipListView