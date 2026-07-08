-- @Author:fenghaibin 
-- @Date: 2019-12-18
-- @Description: 每日好礼V2赠礼cell

local integrateDailyRechargeRwdCell_V2 = class("integrateDailyRechargeRwdCell_V2", function()
    return cc.Layer:create()
end)

function integrateDailyRechargeRwdCell_V2:create()
    local view = integrateDailyRechargeRwdCell_V2.new()
    Drequire("game.WelfareIntegrate.dailyRecharge.integrateDailyRechargeRwdCell_V2_ui"):create(view, 0)
    return view
end

function integrateDailyRechargeRwdCell_V2:refreshCell(info, idx)
	-- utils.dump(info,"integrateDailyRechargeRwdCell_V2:refreshCell")
    self.ui.m_iconSpNode:removeAllChildren()
    self.ui.m_iconNumLabel:setString("")
    -- LibaoCommonFunc.createItemInfoShow(info, self.ui.m_iconSpNode, 76, nil, self.ui.m_iconNumLabel, nil, true)
    LibaoCommonFunc.createRewardItemTouchNode({
    reward = info,
    iconNode = self.ui.m_iconSpNode,
    iconSize = 76,
    numLabel = self.ui.m_iconNumLabel,
    })

    self.isShowFree = info.isShowFree
    self:setParticle()
end

function integrateDailyRechargeRwdCell_V2:setParticle( )	
	self.ui.m_ParticleNode:removeAllChildren()
    local plistPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
	if self.isShowFree == "0" then
	    local par1 = ParticleController:call("createParticleForLua", plistPath .. "meirilibaoyouhua_lizi3.plist")
	    self.ui.m_ParticleNode:addChild(par1)
	else
	    local par1 = ParticleController:call("createParticleForLua", plistPath .. "meirilibaoyouhua_lizi4.plist")
	    self.ui.m_ParticleNode:addChild(par1)
	    local par2 = ParticleController:call("createParticleForLua", plistPath .. "meirilibaoyouhua_lizi5.plist")
	    self.ui.m_ParticleNode:addChild(par2)
	    local par3 = ParticleController:call("createParticleForLua", plistPath .. "meirilibaoyouhua_lizi1.plist")
	    self.ui.m_ParticleNode:addChild(par3)
	end
end

return integrateDailyRechargeRwdCell_V2