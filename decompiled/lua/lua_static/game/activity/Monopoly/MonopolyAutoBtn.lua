-- @Author: yanwei
-- @Date: 2022-08-30 11:57:22
-- @Last Modified by:   yanwei
-- @Last Modified time: 2022-08-30 11:57:22
-- 大富翁自动刷新倍率按钮
local MonopolyAutoBtn = class('MonopolyAutoBtn', cc.Node)

function MonopolyAutoBtn:create()
    local btn = MonopolyAutoBtn.new()
    CCBLoadFile('MonopolyAutoBtn', btn)
    btn:initView()
    return btn
end

function MonopolyAutoBtn:initView()
    self.control = MonopolyController:getInstance()
    local mults = self.control:getActivityPanelByProp('para12')
    self.m_mults = {}
    self.m_idx = 1
    table.insert(self.m_mults, 0)
    if not string.isNilOrEmpty(mults) then
        mults = string.split(mults, '|')
        for i,v in ipairs(mults) do
            table.insert(self.m_mults, tonumber(v))
        end
    end
    self:refreshView()
end

function MonopolyAutoBtn:refreshView()
    local mult = self.m_mults[self.m_idx]
    local spr = "BTN_lvanniu.png"
    local dialog = getLang('351411', mult) --351411=自动刷新：至少{0}格高倍率
    if mult<=0 then
        spr = "BTN_huianniu.png"
        dialog = getLang('351410') --351410=自动刷新关闭
    end
    self.m_autoBtn:setBackgroundSpriteForState(CCLoadSprite:call("createScale9Sprite",spr), CCControlStateNormal)
    self.m_lblAutoBtn:setString(dialog)
end

function MonopolyAutoBtn:onClickAuto()
    self.m_idx = self.m_idx+1
    self.m_idx = (self.m_idx-1)%#self.m_mults+1
    self:refreshView()
end

function MonopolyAutoBtn:getMult()
    -- 倍率
    return self.m_mults[self.m_idx]
end

function MonopolyAutoBtn:reset()
    -- 重置
    self.m_idx = 1
    self:refreshView()
end

return MonopolyAutoBtn
