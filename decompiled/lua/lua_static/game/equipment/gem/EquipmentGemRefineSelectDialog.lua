--[[ 
    装备宝石：选取精炼宝石
    2021.3.12   Awen
 ]]
local EquipmentGemRefineSelectDialog = class("EquipmentGemRefineSelectDialog", function() return PopupBaseView:create() end)
local EquipmentGemController = require("game.equipment.gem.EquipmentGemController").getInstance()

function EquipmentGemRefineSelectDialog.create(data)
    local view = EquipmentGemRefineSelectDialog.new()
    Drequire("game.equipment.gem.EquipmentGemRefineSelectDialog_ui"):create(view, 0)
    view:initView(data)
    return view
end

function EquipmentGemRefineSelectDialog:initView(data)
    registerTouchHandler(self)

    -- 宝石精炼消耗减定值
    local effect6323 = CCCommonUtilsForLua:call("getEffectValueByNum", 6323)
    -- 宝石精炼消耗减百分比
    local effect6324 = CCCommonUtilsForLua:call("getEffectValueByNum", 6324)

    local data = {}
    for _,v in pairs(CCCommonUtilsForLua:getGroupByKey("gem_refine") or {}) do
        local gemid = string.split(v.gemid, ";")
        local make_rate = string.split(v.make_rate, ";")
        local make_consume = string.split(v.make_consume, ";")

        local item = {}
        item.index = v.index
        item.description = v.description
        item.gems = {}
        for i,v in ipairs(gemid or {}) do
            table.insert(item.gems, {
                id = v, 
                view = self, 
                rate = make_rate[i], 
                consume = make_consume[i],
                effect6323 = effect6323,
                effect6324 = effect6324
            })
        end
        table.insert(data, item)
    end
    table.sort(data, function(a, b)
        return atoi(a.index) < atoi(b.index)
    end)

    self.ui:setTableViewDataSource("m_tableView", data)
    self.ui.m_btn:setEnabled(false)
end

function EquipmentGemRefineSelectDialog:setGem(gemId, rate, consume)
    self.gemId = gemId
    self.gemRate = rate
    self.gemConsume = consume
    self.ui.m_btn:setEnabled(true)
end

function EquipmentGemRefineSelectDialog:onEnter()
    registerScriptObserver(self, self.setGem, "EquipmentGemRefineSelectDialog:setGem")
end

function EquipmentGemRefineSelectDialog:onExit()
    unregisterScriptObserver(self, "EquipmentGemRefineSelectDialog:setGem")
end

function EquipmentGemRefineSelectDialog:onCloseButtonClick()
    self:closeSelf()
end

function EquipmentGemRefineSelectDialog:onClickBtn()
    if string.isNilOrEmpty(self.gemId) == false then
        local dic = CCDictionary:create()
        dic:setObject(CCString:create(self.gemId), "gemId")
        dic:setObject(CCString:create(self.gemRate), "rate")
        dic:setObject(CCString:create(self.gemConsume), "consume")

        CCSafeNotificationCenter:postNotification("EquipmentGemRefineView:update", dic)
    end

    self:closeSelf()
end

-------------------------------------------------------------- 
function EquipmentGemRefineSelectDialog:onTouchBegan(x, y)
    self.touchX = x
    self.touchY = y
    if isTouchInsideVis(self.ui.m_sprBg, x, y) then
        return false
    end
    return true
end

function EquipmentGemRefineSelectDialog:onTouchMoved(x, y)
end

function EquipmentGemRefineSelectDialog:onTouchEnded(x, y)
    if not isTouchInsideVis(self.ui.m_sprBg, x, y) and not isTouchInsideVis(self.ui.m_sprBg, self.touchX, self.touchY) then
        self:onCloseButtonClick()
    end
end

return EquipmentGemRefineSelectDialog