--[[
    QuickEquipmentDetailFormationCell_v2020
    一键换装 - 阵法 & 属性总览Cell
]]
local QuickEquipmentDetailFormationCell_v2020 = class('QuickEquipmentDetailFormationCell_v2020', cc.Layer)
local QuickEquipmentController_v2020 = require("game.QuickEquipment_v2020.QuickEquipmentController_v2020")
function QuickEquipmentDetailFormationCell_v2020:create(info, parentView)
    local view = QuickEquipmentDetailFormationCell_v2020.new()
    Drequire("game.QuickEquipment_v2020.QuickEquipmentDetailFormationCell_v2020_ui"):create(view, 0)
    if view:initView(info, parentView) then
        return view
    end
end

function QuickEquipmentDetailFormationCell_v2020:initView(info, parentView)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_nameLayer:setTouchEnabled(true)
    self.ui.m_nameLayer:registerScriptTouchHandler(onTouch)
    self.ui.m_nameLayer:setSwallowsTouches(false)

    local FormationTrainCtr = require('game.formationTrain.FormationTrainCtr')
    self.control = FormationTrainCtr:getInstance()
    self.m_parentView = parentView
    self:setData(info)
    return true
end

function QuickEquipmentDetailFormationCell_v2020:setData(info)
    self.m_cellInfo = info
    if self.m_cellInfo.type == 0 then
        self:setFormationData()
    else
        self:setEffectData()
    end
end

function QuickEquipmentDetailFormationCell_v2020:setFormationData()
    self.ui.m_nameNode:setVisible(true)
    self.ui.m_effectNode:setVisible(false)
    self.ui.m_formationTitle:setString(self.m_cellInfo.name)
    self.ui.m_setGuardBtn:setVisible(not self.m_cellInfo.select)
    self.ui.m_cancelGuardBtn:setVisible(self.m_cellInfo.select)
    self.ui.m_arrow:setRotation(self.m_cellInfo.isOpen and 90 or 0)
end

function QuickEquipmentDetailFormationCell_v2020:setEffectData()
    self.ui.m_nameNode:setVisible(false)
    self.ui.m_effectNode:setVisible(true)

    --{effect = key, total = value, effectConfig = effectConfig, comb = value} effect作用号 total总的属性值 effectConfig作用号的配置 comb套装属性加成
    local effect = self.m_cellInfo.effect
    local effectConfig = effect.effectConfig
    local dialog = effectConfig.dialog
    local valuetype = effectConfig.valuetype
    local strValue = self.control:getValueByValueType(effect.total, valuetype)
    local addStr = strValue
    if effect.comb>0 then
        strValue = self.control:getValueByValueType(effect.comb, valuetype)
        local tabCnt = {addStr, '(', getLang('9711843'), '+', strValue, ')'}--9711843=套装属性
        addStr = table.concat( tabCnt, '')
    end 

    self.ui.m_lblName:setString(getLang(dialog))
    self.ui.m_lblAdd:setString(addStr)
    self.ui.m_bg:setVisible(self.m_cellInfo.subIndex%2 == 1)
    local width = self.ui.m_lblAdd:getPositionX()-self.ui.m_lblName:getPositionX()-self.ui.m_lblAdd:getContentSize().width-10;
    self.ui.m_lblName:setContentSize(cc.size(width, 30))
end

function QuickEquipmentDetailFormationCell_v2020:onTouchBegan(x, y)
    self.m_startTouchPt = cc.p(x, y)
    if touchInside(self.ui.m_mainNode, x, y) and touchInside(self.m_cellInfo.tableView, x, y) then
        return true
    end

    return false
end

function QuickEquipmentDetailFormationCell_v2020:onTouchMoved(x, y)

end

function QuickEquipmentDetailFormationCell_v2020:onTouchEnded(x, y)
    if (cc.pGetDistance(self.m_startTouchPt, cc.p(x, y)) > 10) then
        return
    end
    if touchInside(self.ui.m_mainNode, x, y) then
        -- 点击区域
        self:onClickLayer()
    end
end

function QuickEquipmentDetailFormationCell_v2020:onClickLayer()
    if self.m_cellInfo.type == 0 then
        self.m_parentView:showHideIndex(self.m_cellInfo.globalIdx)
        self.ui.m_arrow:setRotation(self.m_cellInfo.isOpen and 90 or 0)
    end
end

function QuickEquipmentDetailFormationCell_v2020:onClickSetGuard()
    if isFunOpenByKey('formation_train_close_1') then
        LuaController:flyHint("", "", getLang('380038'))
        return
    end
    if self.m_cellInfo.select then
        return
    end
    local function noFunc()
    end

    local function confirmFunc()
        self.m_cellInfo.select = true
        self.ui.m_setGuardBtn:setVisible(not self.m_cellInfo.select)
        self.ui.m_cancelGuardBtn:setVisible(self.m_cellInfo.select)
        self.m_parentView:onUpdateGuard(self.m_cellInfo)
        CCSafeNotificationCenter:postNotification("QuickEquipmentDetailFormationCell_v2020:refreshView", CCInteger:create(self.m_cellInfo.globalIdx))
        QuickEquipmentController_v2020.getInstance().firstPrompt = true 
    end
    
    local  tacticsUid = QuickEquipmentController_v2020.getInstance():getSettingTacticsUid()
    if tacticsUid == nil or tacticsUid == "" then 
        confirmFunc()
    else 

        if not  QuickEquipmentController_v2020.getInstance().firstPrompt then 
            local view = YesNoDialog:show(getLang("360079"), confirmFunc, 0, false, noFunc)
            view:call("setEnforceShow", true)
            YesNoDialog:showCancelButton(view)
           
        else
            confirmFunc()
        end 
      
    end 

end

function QuickEquipmentDetailFormationCell_v2020:onClickCancelGuard()
    if not self.m_cellInfo.select then
        return
    end
    
    self.m_cellInfo.select = false
    self.ui.m_setGuardBtn:setVisible(not self.m_cellInfo.select)
    self.ui.m_cancelGuardBtn:setVisible(self.m_cellInfo.select)
    self.m_parentView:onUpdateGuard(self.m_cellInfo)
end

function QuickEquipmentDetailFormationCell_v2020:refreshView(obj)
    self.m_cellInfo.select = self.m_cellInfo.globalIdx == obj:getValue()
    self.ui.m_setGuardBtn:setVisible(not self.m_cellInfo.select)
    self.ui.m_cancelGuardBtn:setVisible(self.m_cellInfo.select)
end

function QuickEquipmentDetailFormationCell_v2020:onEnter()
    registerScriptObserver(self, self.refreshView, "QuickEquipmentDetailFormationCell_v2020:refreshView")
end

function QuickEquipmentDetailFormationCell_v2020:onExit()
    unregisterScriptObserver(self, "QuickEquipmentDetailFormationCell_v2020:refreshView")
end

return QuickEquipmentDetailFormationCell_v2020