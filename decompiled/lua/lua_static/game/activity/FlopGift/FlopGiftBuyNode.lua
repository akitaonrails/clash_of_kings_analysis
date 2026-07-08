-- @Author:fenghaibin 
-- @Date: 2021-11-03
-- @Description: 翻倍活动 兑换Node

local FlopGiftBuyNode = class("FlopGiftBuyNode", cc.Layer)
function FlopGiftBuyNode:ctor()
	utils.getExtendClass( "Template_ui" ):create(self,"FlopGiftBuyNode.ccbi",0,viewSize,true,
    {'onBtnFlop'})
    self.ui.m_sprNum:setVisible(false)
end

function FlopGiftBuyNode:getMgrIns()
    if not self.m_mgrIns then
        self.m_mgrIns = require("game.activity.FlopGift.FlopGiftMgr").getInstance()
    end
    return self.m_mgrIns
end

function FlopGiftBuyNode:refreshCell(info, idx)
    self.m_info = info
    self.m_idx = idx
    if info.num ~= '-1' then
        self:showNum(atoi(info.num))
    end
end

function FlopGiftBuyNode:showNum( num )
    if num < 0 then
        self.m_curNum = nil
        return 
    end
    self.m_curNum = num 
    self.ui.m_sprNum:setVisible(true)
    self.ui.m_sprFlop:setVisible(false)
    local spriteFrameName = table.concat({"FlopGift_Num0", num, ".png"})
    local picFrame = CCLoadSprite:call("getSF", spriteFrameName)
    if picFrame then
        self.ui.m_sprNum:setSpriteFrame(picFrame)
    end
    if self.m_info.runFlop then
        for i=1,8 do
            local par = ParticleController:call("createParticle", "CrownDown_"..i)
            par:setAutoRemoveOnFinish(true)
            self.ui.m_parNode:addChild(par)
        end
    end
end

function FlopGiftBuyNode:onBtnFlop(pSender, event)
    if utils.delayClickBtn( pSender, 1 ) then
        return
    end
    if table.isNilOrEmpty(self.m_info) or self.m_curNum then
        return
    end
    if not self:getMgrIns():checkAllRewardSelect() then
        -- 351349=请选择要获得的道具
        LuaController:flyHint("","",getLang("351349"))
        return 
    end
    self:getMgrIns():reqRadom(self.m_idx)
end

function FlopGiftBuyNode:runNodeFlop(info)
    self.m_info = info
    local duration = 0.35
    self.ui.m_sprNum:setVisible(false)
    self.ui.m_sprFlop:setVisible(true)
    local ro1 = cc.RotateTo:create(duration, cc.vec3(0,100,0))
    local function callback()
        local ro2 = cc.RotateTo:create(0, cc.vec3(0,0,0))
        local seq2 = cc.Sequence:create(ro2)
        self.ui.m_sprFlop:runAction(seq2)
        self:showNum(atoi(self.m_info.num))
    end
    local func = cc.CallFunc:create(callback)
    local seq1 = cc.Sequence:create(ro1, func)
    self.ui.m_sprFlop:runAction(seq1)
end

return FlopGiftBuyNode