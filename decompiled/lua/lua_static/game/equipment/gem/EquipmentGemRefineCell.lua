--[[ 
    装备宝石：精炼单元格
    @author: Awen
    @date: 2021-03-18
 ]]
local EquipmentGemRefineCell = class("EquipmentGemRefineCell", cc.TableViewCell)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemRefineCell:create(data)
    local ret = EquipmentGemRefineCell.new()
    if CCCommonUtilsForLua:isFunOpenByKey("gem_decompose_new") then
        Drequire("game.equipment.gem.EquipmentGemRefineNewCell_ui"):create(ret)
    else
        Drequire("game.equipment.gem.EquipmentGemRefineCell_ui"):create(ret)
    end
    ret:initView(data)
    return ret
end

function EquipmentGemRefineCell:initView(data)
    local function onTouch(eventType, x, y)  
        if eventType == "began" then  
            return self:onTouchBegan(x, y)  
        elseif eventType == "moved" then  
            return self:onTouchMoved(x, y)  
        else  
            return self:onTouchEnded(x, y)  
        end
    end
    self.ui.m_layerRoot:setTouchEnabled(true)
    self.ui.m_layerRoot:registerScriptTouchHandler(onTouch)
    self.ui.m_layerRoot:setSwallowsTouches(false)

    if CCCommonUtilsForLua:isFunOpenByKey("gem_decompose_new") then
        local maskSprite = CCLoadSprite:call("createSprite", "gem_BG_xuanzhongguang_da.png")
        maskSprite:setScale(1)
        self.ui.m_nodeSel:addChild(maskSprite)
    else
        local maskSprite = CCLoadSprite:call("createSprite", "Items_icon_xuanzhong_1.png")
        maskSprite:setScale(1.65)
        self.ui.m_nodeSel:addChild(maskSprite)
    end

    self:setData(data)
end

function EquipmentGemRefineCell:setData(data)
    self.data = data
    EquipmentGemController:addGemIcon(data, self.ui.m_nodeIcon, self.ui.m_labelName, self.ui.m_labelLevel)
    local bgPath = CCCommonUtilsForLua:call("getToolBgByColor", atoi(data.color))
    local bg = CCLoadSprite:call("createSprite", bgPath)
    CCCommonUtilsForLua:call('setSpriteMaxSize', bg, 130, true)
    self.ui.m_nodeIcon:addChild(bg, -1)

    self:setLock()
    self:setSelect()
end

function EquipmentGemRefineCell:setLock()
    local frameName = atoi(self.data.lock) == 0 and "ICON_suo02.png" or "ICON_suo01.png"
    local frame = CCLoadSprite:call("getSF", frameName)
    if frame then
        self.ui.m_sprLock:setSpriteFrame(frame)
    end
end

function EquipmentGemRefineCell:setSelect()
    if self.data.extra.isSelect and atoi(self.data.lock) == 0 then
        self.ui.m_nodeSel:setVisible(true)
    else
        self.ui.m_nodeSel:setVisible(false)
    end
end

function EquipmentGemRefineCell:refresh(dict)
    if dict then
        local data = dictToLuaTable(dict)
        if data and data.uuid == self.data.uuid then
            self.data.lock = data.lock
            if atoi(self.data.lock) == 1 then
                if self.data.extra.isSelect then
                    self.data.extra.isSelect = false
                    local dict = CCDictionary:create()
                    dict:setObject(CCBool:create(self.data.extra.isSelect), "op")
                    dict:setObject(CCString:create(self.data.refine), "refine")
                    CCSafeNotificationCenter:postNotification("EquipmentGemRefineView:updateTempAdd", dict)
                end
            end
            self:setLock()
            self:setSelect()
        end
    end
end

function EquipmentGemRefineCell:onEnter()
    registerScriptObserver(self, self.refresh, "EquipmentGemRefineCell:refresh")
end

function EquipmentGemRefineCell:onExit()
    unregisterScriptObserver(self, "EquipmentGemRefineCell:refresh")
end

function EquipmentGemRefineCell:onClickBtnLock()
    require("game.equipment.gem.EquipmentGemCommand").reqLock(self.data.uuid, atoi(self.data.lock) == 0 and 1 or 0)
end

function EquipmentGemRefineCell:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    return isTouchInsideVis(self.ui.m_layerRoot, x, y)
end

function EquipmentGemRefineCell:onTouchMoved(x, y)
end

function EquipmentGemRefineCell:onTouchEnded(x, y)
    if type(x) ~= "number" then
        return
    end

    if isTouchInsideVis(self.ui.m_layerRoot, self.touchX, self.touchY) and isTouchInsideVis(self.ui.m_layerRoot, x, y) then
        if atoi(self.data.lock) == 0 then
            self.data.extra.isSelect = not self.data.extra.isSelect
            self:setSelect()
    
            local dict = CCDictionary:create()
            dict:setObject(CCBool:create(self.data.extra.isSelect), "op")
            dict:setObject(CCString:create(self.data.refine), "refine")
            CCSafeNotificationCenter:postNotification("EquipmentGemRefineView:updateTempAdd", dict)
        end
    end
end

return EquipmentGemRefineCell