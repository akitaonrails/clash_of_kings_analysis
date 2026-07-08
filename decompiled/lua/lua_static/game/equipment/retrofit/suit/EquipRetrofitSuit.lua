-- @Author: yanwei
-- @Date: 2022-01-12 18:05:11
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-01-12 18:05:11
-- 套装改造
local EquipRetrofitSuit = class('EquipRetrofitSuit', PopupBaseView)

function EquipRetrofitSuit:create(eUuid)
    local view = EquipRetrofitSuit.new()
    Drequire("game.equipment.retrofit.suit.EquipRetrofitSuit_ui"):create(view, 1)
    if view:initView(eUuid) then
        return view
    end
end

function EquipRetrofitSuit:initView(eUuid)
    self.m_eUuid = eUuid
    self.control = EquipRetrofitController:getInstance()
    self.retrofitModel = self.control:getRetrofitModel()
    self.configModel = self.control:getConfigModel()
    local equipInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_eUuid)
    self.m_equipCfg = self.configModel:getEquipDataById(equipInfo:call('getEquipId'))
    local suit_max = tonumber(self.m_equipCfg.suit_max or 2)
    self.m_suitItems = {}
    for i = 1, suit_max do
        local item = Drequire('game.equipment.retrofit.suit.EquipRetrofitSuitNode'):create(i)
        self.ui['m_nodeItem'..i]:addChild(item)
        table.insert(self.m_suitItems, item)
    end
    return true
end

function EquipRetrofitSuit:updateView(showPowerAni)
    local power = 0
    self._equipInfo = EquipmentController:call("getInstance"):call("getMyEquipInfoByUuid", self.m_eUuid)
    local retrofitSuits = self.retrofitModel:getRetrofitSuits(self._equipInfo:call('getSuitIdsStr'), self._equipInfo:call('getEquipId'))
    for i,v in ipairs(retrofitSuits) do
        local item = self.m_suitItems[i]
        item:updateView(retrofitSuits, self._equipInfo)
        if PowerCtrl:getInstance():isOpenEquipNewPower() then
            power = power + EquipmentController:getEquipmentSuitPower(v.suitId)
        end
    end

    if PowerCtrl:getInstance():isOpenEquipNewPower() and showPowerAni then
        local subPower = power - self.curPower
        PowerCtrl:getInstance():showPowerAni(self, subPower)
    end
    self.curPower = power
end

function EquipRetrofitSuit:onClickClose()
    self:call('closeSelf')
end

function EquipRetrofitSuit:onClickRules()
    -- 说明
    --681820=说明 52376332=套装改造分页说明
    local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(getLang("52376332"),{title = getLang("681820")})
	PopupViewController:addPopupView(view)
end

function EquipRetrofitSuit:onSuitChange(tbl)
    local success = tbl.success
    -- 52376257=成功
    -- 52376258=失败
    local dialog = '52376257'
    if success == '0' then
        dialog = '52376258'
    end
    LuaController:flyHint("", "", getLang(dialog))
    self:updateView(true)
end

function EquipRetrofitSuit:onEnter()
    -- body
    self:updateView(false)
    gNotifierCenter:listen(Events.EquipRetrofitOnSuitChange, self.onSuitChange, self)
end

function EquipRetrofitSuit:onExit()
    -- body
    gNotifierCenter:ignore(Events.EquipRetrofitOnSuitChange, self.onSuitChange, self)
end

return EquipRetrofitSuit