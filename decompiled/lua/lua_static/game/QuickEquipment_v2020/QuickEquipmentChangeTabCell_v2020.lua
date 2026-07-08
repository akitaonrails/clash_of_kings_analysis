--[[
    QuickEquipmentChangeTabCell_v2020
    领主配置界面-页签Cell
]]
local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")

local QuickEquipmentChangeTabCell_v2020 = class("QuickEquipmentChangeTabCell_v2020", function()
    return cc.Layer:create()
end)

QuickEquipmentChangeTabCell_v2020.__index = QuickEquipmentChangeTabCell_v2020
function QuickEquipmentChangeTabCell_v2020:create(idx)
    local ret = QuickEquipmentChangeTabCell_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentChangeTabCell_v2020_ui"):create(ret)
    if ret:initView() then
        return ret
    end
end

function QuickEquipmentChangeTabCell_v2020:initView()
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

function QuickEquipmentChangeTabCell_v2020:refreshCell(info , idx)
    if nil == info then 
        return
    end
    self.m_info = info
    self.m_index = idx
    self.ui.m_descLabel2:setString(getLang(self.m_info.title))
    self.ui.spr_lock:setVisible(not self.m_info.isOpen)
    self.ui.m_descLabel2:setVisible(self.m_info.isOpen)
    self.ui.spr_clicked:setVisible(self.m_info.clicked)
    self.m_isEnable = not self.m_info.clicked
    self:refreshTips()
end

function QuickEquipmentChangeTabCell_v2020:onEnter()
    registerScriptObserver(self, self.refreshClickState, "QuickEquipmentChangeTabCell_v2020_clicked")
    registerScriptObserver(self, self.refreshTips, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentChangeTabCell_v2020:onExit()
    CCSafeNotificationCenter:unregisterScriptObserver(self, "QuickEquipmentChangeTabCell_v2020_clicked")
    CCSafeNotificationCenter:unregisterScriptObserver(self, "QuickEquipSetDataCmd_v2020:handleReceive")
end

function QuickEquipmentChangeTabCell_v2020:refreshTips()
    local equipLackTbl = QuickEquipmentController_v2020.getInstance():getEquipLackTbl()
    local curIndex = QuickEquipmentController_v2020.getInstance().m_curIndex

    self.ui.m_redSprite:setVisible(false)
    self.ui.m_redTips:setVisible(false)
    local lackInfo = equipLackTbl[curIndex]
    if lackInfo then
        local type = self.m_info.type
        if type == 1 then
            local showNum = atoi(lackInfo.generalLackEquipNum)
            if showNum > 0 then
                self.ui.m_redSprite:setVisible(true)
                self.ui.m_redTips:setVisible(true)
                self.ui.m_redTips:setString(showNum)
            end
        elseif type == 2 then
            local showNum = atoi(lackInfo.talentLackNum)
            if showNum > 0 then
                self.ui.m_redSprite:setVisible(true)
                self.ui.m_redTips:setVisible(true)
                self.ui.m_redTips:setString(showNum)
            end
        elseif type == 3 then
            local showNum = atoi(lackInfo.crystalLackNum)
            if showNum > 0 then
                self.ui.m_redSprite:setVisible(true)
                self.ui.m_redTips:setVisible(true)
                self.ui.m_redTips:setString(showNum)
            end
        elseif type == 4 then
            local showNum = atoi(lackInfo.dragonLackNum)
            if showNum > 0 then
                self.ui.m_redSprite:setVisible(true)
                self.ui.m_redTips:setVisible(true)
                self.ui.m_redTips:setString(showNum)
            end
        elseif type == 5 then
            local showNum = atoi(lackInfo.formationLackNum)
            if showNum > 0 then
                self.ui.m_redSprite:setVisible(true)
                self.ui.m_redTips:setVisible(true)
                self.ui.m_redTips:setString(showNum)
            end
        elseif type == 6 then
            local showNum = atoi(lackInfo.magicLackNum)
            if showNum > 0 then
                self.ui.m_redSprite:setVisible(true)
                self.ui.m_redTips:setVisible(true)
                self.ui.m_redTips:setString(showNum)
            end
        elseif type == 7 then
            local showNum = atoi(lackInfo.wunderLackNum)
            if showNum > 0 then
                self.ui.m_redSprite:setVisible(true)
                self.ui.m_redTips:setVisible(true)
                self.ui.m_redTips:setString(showNum)
            end
        elseif type == 8 then
            local showNum = atoi(lackInfo.crownLackNum)
            if showNum > 0 then
                self.ui.m_redSprite:setVisible(true)
                self.ui.m_redTips:setVisible(true)
                self.ui.m_redTips:setString(showNum)
            end
        end
    end
end

function QuickEquipmentChangeTabCell_v2020:refreshClickState( dict )
    local tbl = dictToLuaTable(dict)
    if tbl.idx and tonumber(tbl.idx) ~= self.m_index then
        self.ui.spr_clicked:setVisible(false)
        self.m_isEnable = true
    end
end

function QuickEquipmentChangeTabCell_v2020:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if touchInside(self.ui.m_touchNode, x, y) and touchInside(self.m_info.tableView, x, y) then
        return true
    end

    return false
end

function QuickEquipmentChangeTabCell_v2020:onTouchMoved(x, y)

end

function QuickEquipmentChangeTabCell_v2020:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    if touchInside(self.ui.m_touchNode, x, y) then
        -- 点击区域
        self:onTabClicked()
    end
end

function QuickEquipmentChangeTabCell_v2020:onTabClicked()
    if not self.m_info.isOpen or not self.m_isEnable then
        return
    end

    if self.m_info.checkOpenFunc and not self.m_info.checkOpenFunc() then
        return
    end

    self.m_isEnable = false
    self.ui.spr_clicked:setVisible(true)

    -- 修改一下，怀旧服type与index不同
    self.m_info.onTabChange(self.m_index+1)

    local dict = CCDictionary:create() 
    dict:setObject(CCString:create(self.m_index), "idx")
    CCSafeNotificationCenter:postNotification("QuickEquipmentChangeTabCell_v2020_clicked", dict) 
end

return QuickEquipmentChangeTabCell_v2020