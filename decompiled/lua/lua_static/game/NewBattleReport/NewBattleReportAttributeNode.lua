
local MailExtraManager = require('game.Mail.extra.MailExtraManager')
local ShowType = {
    all = 1,
    hero = 2,
    dragon = 3,
}

local MailBattleReportAttributeLayer = Drequire("game.Mail.MailBattleReportNode").MailBattleReportAttributeLayer
local NewBattleReportAttributeNode = class("NewBattleReportAttributeNode", function() return cc.Layer:create() end )

function NewBattleReportAttributeNode:create(parentView, _data, _isAtk, mailInfo)
    local view = NewBattleReportAttributeNode.new()
    Drequire("game.NewBattleReport.NewBattleReportAttributeNode_ui"):create(view)
    if view:initView(parentView, _data, _isAtk, mailInfo) then
        return view
    end
end

function NewBattleReportAttributeNode:initView(parentView, _data, _isAtk, mailInfo)
    self.m_parentView = parentView
    self.m_isAtk = _isAtk
    self.m_mailInfo = mailInfo
    self.m_index = 1
	self.m_heightTop = 130
    self.m_heightButtom = 130
    self.m_layerAttribute = MailBattleReportAttributeLayer.createNoTitle(parentView, _data, _isAtk, mailInfo)
    self.ui.m_content:addChild(self.m_layerAttribute)
    self.m_dataMap = {
        all = self.m_layerAttribute.data
    }
    self:onSetIndex(self.m_index)
    return true
end

function NewBattleReportAttributeNode:resetBtnDetailPosition()
    local y = self.ui.m_content:getPositionY() - self.m_layerAttribute:getHeight() - self.m_heightButtom / 2
    self.ui.m_btnDetail:setPositionY(y)
end

function NewBattleReportAttributeNode:onSetIndex(index)
    self.m_index = index
    for key, value in pairs(ShowType) do
        self.ui["m_spSelect" .. value]:setVisible(index == value)
    end
    self:resetBtnDetailPosition()
end

function NewBattleReportAttributeNode:setData(attacker, defender)
    local left = nil
    local right = nil
    if self.m_isAtk then
        left = attacker.effects or {}
        right = defender.effects or {}
    else
        left = defender.effects or {}
        right = attacker.effects or {}
    end

    local mapData = {}
    for key, value in pairs(ShowType) do
        if key ~= "all" then
            if not mapData[key] then
                mapData[key] = {}
            end
            local effect = left[key] or {}
            for k, v in pairs(effect) do
                local _value = tonumber(v) or 0
                if _value > 0.0001 or _value < -0.0001 then 
                    mapData[key][k] = {
                        left = value,
                        right = 0,
                    }
                end
            end
            effect = right[key] or {}
            for k, v in pairs(effect) do
                local _value = tonumber(v) or 0
                if _value > 0.0001 or _value < -0.0001 then 
                    if mapData[key][k] then
                        mapData[key][k].right = value
                    else
                        mapData[key][k] = {
                            left = 0,
                            right = value,
                        }
                    end
                end
            end
        end
    end
    self.m_effectData = mapData
end

function NewBattleReportAttributeNode:getHeight()
    return self.m_heightTop + self.m_layerAttribute:getHeight() + self.m_heightButtom
    -- return self.m_heightTop + self.m_layerAttribute:getHeight()
end

function NewBattleReportAttributeNode:onClickShowAll()
    if self.m_index == ShowType.all then
        return
    end
    self.m_layerAttribute:resetList(self.m_dataMap.all)
    self:onSetIndex(ShowType.all)
    self.m_parentView:refresh(0)
end

function NewBattleReportAttributeNode:onClickShowHero()
    if self.m_index == ShowType.hero then
        return
    end
    if not self.m_effectData then
        return
    end
    if not self.m_dataMap.hero then
        self.m_dataMap.hero = self.m_layerAttribute:setDataByTable(self.m_effectData.hero, self.m_mailInfo)
    end
    if self.m_dataMap.hero then
        self.m_layerAttribute:resetList(self.m_dataMap.hero)
        self:onSetIndex(ShowType.hero)
        self.m_parentView:refresh(0)
    end
end

function NewBattleReportAttributeNode:onClickShowDragon()
    if self.m_index == ShowType.dragon then
        return
    end
    if not self.m_effectData then
        return
    end
    if not self.m_dataMap.dragon then
        self.m_dataMap.dragon = self.m_layerAttribute:setDataByTable(self.m_effectData.dragon, self.m_mailInfo)
    end
    if self.m_dataMap.dragon then
        self.m_layerAttribute:resetList(self.m_dataMap.dragon)
        self:onSetIndex(ShowType.dragon)
        self.m_parentView:refresh(0)
    end
end

function NewBattleReportAttributeNode:onClickShowDetail()
    -- local extraManager = MailExtraManager:getInstance()
    -- if extraManager:isMailOpen(self.m_mailInfo) or  CCCommonUtilsForLua:isFunOpenByKey("Green_VisualBattleReport_Test") then
    --     local atkMVP = self.m_mailInfo:getProperty('atkMvp')
    --     local defMVP = self.m_mailInfo:getProperty('defMvp')
    --     if atkMVP or defMVP then  
    --         local view = Drequire("game.NewBattleReport.NewMailBattleReportDetailView").create(self.m_mailInfo, self.m_isAtk)
    --         PopupViewController:addPopupView(view)
    --         return 
    --     end
    -- end

    -- local view = Drequire("game.Mail.detail.MailBattleReportDetailView").create(self.m_mailInfo)
    -- PopupViewController:addPopupView(view)
    local view = Drequire("game.NewBattleReport.NewMailBattleReportDetailView").create(self.m_mailInfo, self.m_isAtk)
    PopupViewController:addPopupView(view)
end

return NewBattleReportAttributeNode