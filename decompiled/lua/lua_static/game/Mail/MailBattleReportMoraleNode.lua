--[[ 
    战报：士气加成
    2019.11.22  Awen
 ]]

local MailBattleReportMoraleNode = class("MailBattleReportMoraleNode", function() return cc.Layer:create() end )
local MailManager = require("game.Mail.MailManager").getInstance()
local EFFECT_KEY1 = "5880"
local EFFECT_KEY2 = "5881"
local EFFECT_GROUP1 = "5882"
local EFFECT_GROUP2 = "5883"
local moraleEffectTbl = {EFFECT_KEY1,EFFECT_KEY2,EFFECT_GROUP1,EFFECT_GROUP2}

function MailBattleReportMoraleNode.create(dict)
    local ret = MailBattleReportMoraleNode.new()
    ret:initView(dict)
    return ret
end

function MailBattleReportMoraleNode.inTbl(value, tbl)
    for k,v in ipairs(tbl) do
        if v == value then
            return true
        end 
    end
    return false
end

function MailBattleReportMoraleNode:initView( dict )
    local _data = dictToLuaTable(dict)
    -- dump(_data, 'MailBattleReportMoraleNode:initView')
    local proxy = cc.CCBProxy:create()
    local ccbiURL = "ccbi/NEW_BattleReport2_Morale.ccbi"
    local nodeccb = CCBReaderLoad(ccbiURL, proxy, self)
    if nodeccb == nil then
        return
    end

    self.v_nodeHeight = 0
    local _arrayEffect = {_data.leftEffect, _data.rightEffect}
    local _noEffect = true
    local _dataEffect = {}
    for i,v in ipairs(_arrayEffect or {}) do
		for _,vv in pairs(v or {}) do
            for kkk,vvv in pairs(vv or {}) do
                if self.inTbl(kkk, moraleEffectTbl) then
                    local _value = tonumber(vvv) or 0
                    if _value > 0.0001 or _value < -0.0001 then 
                        _dataEffect[kkk] = _dataEffect[kkk] or {}
                        if i == 1 then
                            _dataEffect[kkk].left = _value
                        else
                            _dataEffect[kkk].right = _value
                        end
                        _noEffect = false
                    end
                end
			end
		end
	end

    if _noEffect then
        return
    end
    
    -- dump(_dataEffect, '_dataEffect', 10)
	local _dataShow = MailManager:getShowEffect(_dataEffect, atoi(_data.isAtk) > 0)

    -- dump(_dataShow, '_dataShow', 10)
    if #_dataShow > 0 then
        self:addChild(nodeccb)
        self.v_nodeHeight = self.m_nodeRoot:getContentSize().height
        self:setPositionY(atoi(_data.totalH))

        self.m_labelTitle1:setString(getLang("10010079"))   --10010079=士气加成
        self.m_labelTitle2:setString(getLang("10010079"))   --10010079=士气加成

        for i,v in ipairs(_dataShow or {}) do
            self["m_labelKey1" .. i]:setString(getLang(v.name))
            self["m_labelKey2" .. i]:setString(getLang(v.name))

            local _mark = ""
            if v.mark == 1 then
                _mark = "-"
            elseif v.mark == 2 then
                _mark = "+"
            end
    
            local _type = ""
            if v.type == 0 or v.type == 2 then
                _type = "%"
            end
            if v.type == 2 then
                self["m_labelValue1" .. i]:setString(string.format("%s%0.1f%s", _mark, v.valueLeft / 10, _type))
                self["m_labelValue2" .. i]:setString(string.format("%s%0.1f%s", _mark, v.valueRight / 10, _type))
            else
                self["m_labelValue1" .. i]:setString(string.format("%s%d%s", _mark, v.valueLeft, _type))
                self["m_labelValue2" .. i]:setString(string.format("%s%d%s", _mark, v.valueRight, _type))
            end
        end
    end
end

function MailBattleReportMoraleNode:getHeight()
    return self.v_nodeHeight
end

return MailBattleReportMoraleNode