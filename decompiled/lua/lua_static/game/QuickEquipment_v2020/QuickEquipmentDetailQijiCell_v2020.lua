--[[
    QuickEquipmentDetailQijiCell_v2020
    一键换装 - 奇迹 Cell
]]

local QuickEquipmentDetailQijiCell_v2020 = class("QuickEquipmentDetailQijiCell_v2020", function()
    return cc.Layer:create()
end)


function QuickEquipmentDetailQijiCell_v2020:create(idx)
    local view = QuickEquipmentDetailQijiCell_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailQijiCell_v2020_ui"):create(view, 0)
    if view ~= nil and view:initView() then
        return view
    end
end

function QuickEquipmentDetailQijiCell_v2020:initView()
    self.m_labelNameArr = {}
    self.m_labelDataArr = {}
    for index = 1, 3 do
        table.insert(self.m_labelNameArr, self.ui["m_labelName"..tostring(index)])
        table.insert(self.m_labelDataArr, self.ui["m_labelData"..tostring(index)])
    end
    
    return true
end

function QuickEquipmentDetailQijiCell_v2020:onEnter()
    registerScriptObserver(self, self.refreshView, "QuickEquipmentDetailQijiCell_v2020:refreshView")
end

function QuickEquipmentDetailQijiCell_v2020:onExit()
    unregisterScriptObserver(self, "QuickEquipmentDetailQijiCell_v2020:refreshView")
end

function QuickEquipmentDetailQijiCell_v2020:refreshCell(info, idx)
    self.m_data = info

    self.ui.m_icon:setSpriteFrame(CCLoadSprite:loadResource(self.m_data.icon .. ".png"))

    local textId = 160582
    local nOrder = tonumber(self.m_data.order)
    if nOrder >= 1 and nOrder <= 10 then -- 文本中只配了十级光耀
        textId = textId + self.m_data.order
    end 
    self.ui.m_labelTitle:setString(getLang(tostring(textId)))

    if not self.m_data.isOpen then
        self.ui.m_activeBtn:setVisible(true)
        self.ui.m_activeBtn:setEnabled(false)
        self.ui.m_cancelBtn:setVisible(false)
    else
        local select = self.m_data.isSelect
        self.ui.m_activeBtn:setVisible(not select)
        self.ui.m_cancelBtn:setVisible(select)
        if not select then
            self.ui.m_activeBtn:setEnabled(true)
        end
    end

    local bufftextArr = string.split(self.m_data.dialog, "|")
    local buffNumArr = string.split(self.m_data.para, "|")
    for index = 1, 3 do
        if bufftextArr[index] then
            self.m_labelNameArr[index]:setString(getLang(bufftextArr[index]))

            local numArr =  string.split(buffNumArr[index], ",")
            local effectNum = "0"
            if numArr[2] then
                local format1 = CCCommonUtilsForLua:call("getEffPM",tostring(numArr[1]))
                local format2 = CCCommonUtilsForLua:call("getEffFormat",tostring(numArr[1]))
                effectNum = format1 .. numArr[2] .. format2
            end
            self.m_labelDataArr[index]:setString(effectNum)
        else
            self.m_labelNameArr[index]:setString("")
            self.m_labelDataArr[index]:setString("")
        end
    end
end

function QuickEquipmentDetailQijiCell_v2020:onClickActive()
    if self.m_data.isSelect then
        return
    end

    self.m_data.isSelect = true
    self.ui.m_activeBtn:setVisible(not self.m_data.isSelect)
    self.ui.m_cancelBtn:setVisible(self.m_data.isSelect)
    self.m_data.parentView:onUpdateSelect(self.m_data)
    CCSafeNotificationCenter:postNotification("QuickEquipmentDetailQijiCell_v2020:refreshView", CCString:create(self.m_data.order))
end

function QuickEquipmentDetailQijiCell_v2020:onClickCancel()
    if not self.m_data.isSelect then
        return
    end
    
    self.m_data.isSelect = false
    self.ui.m_activeBtn:setVisible(not self.m_data.isSelect)
    self.ui.m_cancelBtn:setVisible(self.m_data.isSelect)
    self.m_data.parentView:onUpdateSelect(self.m_data)
    CCSafeNotificationCenter:postNotification("QuickEquipmentDetailQijiCell_v2020:refreshView", CCString:create(""))
end

function QuickEquipmentDetailQijiCell_v2020:refreshView(obj)
    self.m_data.isSelect = self.m_data.order == obj:getCString()
    self.ui.m_activeBtn:setVisible(not self.m_data.isSelect)
    self.ui.m_cancelBtn:setVisible(self.m_data.isSelect)
end


return QuickEquipmentDetailQijiCell_v2020