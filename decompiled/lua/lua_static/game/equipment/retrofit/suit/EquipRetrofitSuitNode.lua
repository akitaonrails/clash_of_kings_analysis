-- @Author: yanwei
-- @Date: 2022-01-12 18:42:11
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-01-12 18:42:11
-- 套装改造 单个位置
local EquipRetrofitSuitNode = class('EquipRetrofitSuitNode', cc.Node)

function EquipRetrofitSuitNode:create(idx)
    local node = EquipRetrofitSuitNode.new()
    CCBLoadFile('EquipRetrofitSuitNode', node)
    node:initView(idx)
    return node
end

function EquipRetrofitSuitNode:initView(idx)
    registerNodeEventHandler(self)
    self.control = EquipRetrofitController:getInstance()
    self.retrofitModel = self.control:getRetrofitModel()
    self.configModel = self.control:getConfigModel()
    self.m_idx = idx
    self.m_selectItemId = nil --选中的道具id

    self.m_lblTitle:setString(getLang('683300')..self.m_idx) --套装
    self.m_lblDesc:setString(getLang('52376270')) --52376270=套装替换成功后，原套装属性失效且部件消失
    CCCommonUtilsForLua:setButtonTitle(self.m_btnChange, getLang('105260')) --确定
    CCCommonUtilsForLua:setButtonTitle(self.m_btnPreview, getLang('52376335')) --52376335=变更预览
end

function EquipRetrofitSuitNode:updateView(retrofitSuits, equipInfo)
    -- body
    self.m_retrofitSuits = retrofitSuits
    self.m_info = self.m_retrofitSuits[self.m_idx]
    self.m_equipInfo = equipInfo

    local suitId = nil
    local rate = ''
    local rateDialog = ''
    self.m_btnPreview:setVisible(not not self.m_selectItemId)
    if self.m_selectItemId then
        local cfg = self.configModel:getRetrofitSuitByItemId(self.m_selectItemId)
        if cfg then
            suitId = cfg.suit_id
            -- 221209=成功率
            rate = cfg.rate
            rate = string.split(rate, '|')
            rate = string.format('%.2f%%', tonumber(rate[1])/tonumber(rate[2])*100)
            rateDialog = getLang('221209')..'\n'..rate
        end
    end
    self.m_lblRate:setString(rateDialog)
    self.m_rate = rate
    self.m_btnChange:setEnabled(not not suitId)

    if self.m_info.suitId then
        local heroId = self.m_equipInfo:call("getHeroId")
        local suitsInfo = EquipmentController:getSuitsByHeroId(heroId, atoi(self.m_info.suitId))
        if not table.isNilOrEmpty(suitsInfo) then
            -- 替换
            self:refreshItem(self.m_info.suitId, 1)
            self:refreshItem(suitId, 2)
            self.m_btnAdd2:setEnabled(true)
        else
            --添加
            self:refreshItem(nil, 1)
            self.m_btnAdd1:setEnabled(false)
            self.m_sprAdd1:setVisible(false)
            self:refreshItem(suitId, 2)
            self.m_btnAdd2:setEnabled(true)
        end
    else
        --添加
        self:refreshItem(nil, 1)
        self.m_btnAdd1:setEnabled(false)
        self.m_sprAdd1:setVisible(false)
        self:refreshItem(suitId, 2)
        self.m_btnAdd2:setEnabled(true)
    end
end

function EquipRetrofitSuitNode:refreshItem(suitId, idx)
    local m_sprSuit = self['m_sprSuit'..idx]
    local m_sprAdd = self['m_sprAdd'..idx]
    local m_btnAdd = self['m_btnAdd'..idx]
    local wear = suitId ~= nil
    m_sprSuit:setVisible(wear)
    m_sprAdd:setVisible(not wear)
    m_btnAdd:setEnabled(not wear)
    if wear then
        local suitCfg = self.configModel:getSuitDataById(suitId)
        local icon = CCLoadSprite:loadResource(string.format("%s.png", suitCfg.icon))
        m_sprSuit:setSpriteFrame(icon)
    end
end

function EquipRetrofitSuitNode:onClickAdd1()
    -- body
    local view = Drequire('game.equipment.retrofit.suit.SuitStoneSelect.lua'):create(self.m_equipInfo, self.m_idx)
    PopupViewController:addPopupView(view)
end

function EquipRetrofitSuitNode:onClickAdd2()
    -- body
    -- 套装2未安装时，点击套装1加号弹出提示
    if self.m_idx == 1 then
        local info2 = self.m_retrofitSuits[2]
        if not info2.suitId then
            --52376334=套装2未安装！请先安装套装2。
            CCCommonUtilsForLua:call("flyHint", "", "", getLang("52376334"))
            return
        end
    end
    local view = Drequire('game.equipment.retrofit.suit.SuitStoneSelect.lua'):create(self.m_equipInfo, self.m_idx)
    PopupViewController:addPopupView(view)
end

function EquipRetrofitSuitNode:onClickChange()
    -- 更换
    if not self.m_selectItemId then
        return
    end
    local function done()
        local cmdManager = self.control:getCmdManager()
        local uuid = self.m_equipInfo:call('getUuid')
        local itemId = self.m_selectItemId
        local index = self.m_idx-1 --从0开始
        cmdManager:reqSuitChange(uuid, itemId, index)
        self.m_selectItemId = nil
    end
    --52376347=当前成功率为：{0} \n请确认是否安装？
    if CCCommonUtilsForLua:isFunOpenByKey("equipment_retrofit_return") and self.m_info.suitId then
        local cfg = self.configModel:getRetrofitSuitByItemId(self.m_selectItemId)
        local targetInfo = self.configModel:getSuitDataById(cfg.suit_id)
        local srcInfo = self.configModel:getSuitDataById(self.m_info.suitId)
        local dialog = Drequire('game.equipment.retrofit.suit.EquipRetrofitSuitDialog'):create(srcInfo,targetInfo,getLang('52376347', self.m_rate), done)
        PopupViewController:addPopupView(dialog)
    else
        YesNoDialog:show(getLang('52376347', self.m_rate), done)
    end
end

function EquipRetrofitSuitNode:onClickPreview()
    -- 预览
    local from_suitId = self.m_info.suitId
    local to_suitId = nil
    if self.m_selectItemId then
        local cfg = self.configModel:getRetrofitSuitByItemId(self.m_selectItemId)
        to_suitId = cfg.suit_id
    end
    local view = Drequire('game.equipment.retrofit.suit.EquipRetrofitSuitPreview'):create(from_suitId, to_suitId)
    PopupViewController:addPopupView(view)
end

function EquipRetrofitSuitNode:onSelectItem(stoneCfg, pos)
    -- 选择item
    self.m_selectItemId = stoneCfg.item_id
    if pos ~= self.m_idx then
        self.m_selectItemId = nil
    end
    self:updateView(self.m_retrofitSuits, self.m_equipInfo)
end

function EquipRetrofitSuitNode:onEnter()
    gNotifierCenter:listen(Events.EquipRetrofitSuitsChangeSelectStoneItem, self.onSelectItem, self)
end

function EquipRetrofitSuitNode:onExit()
    gNotifierCenter:ignoreScope(self)
end

return EquipRetrofitSuitNode