-- @Author:fenghaibin 
-- @Date: 2020-03-27
-- @Description: 每日礼包组 赠礼cell

local DailyRechargeGreenRwdCell = class("DailyRechargeGreenRwdCell", function()
    return cc.Layer:create()
end)

function DailyRechargeGreenRwdCell:create()
    local view = DailyRechargeGreenRwdCell.new()
    utils.getExtendClass( "Template_ui" ):create(view,"integrateDailyRechargeRwdCell_V2.ccbi",0,nil,true,nil)
    return view
end

function DailyRechargeGreenRwdCell:refreshCell(info, idx)
    self.ui.m_iconSpNode:removeAllChildren()
    self.ui.m_iconNumLabel:setString("")
    LibaoCommonFunc.createRewardItemTouchNode({
    reward = info,
    iconNode = self.ui.m_iconSpNode,
    iconSize = 76,
    numLabel = self.ui.m_iconNumLabel,
    })
    self.isShowFree = info.isShowFree
    self:setParticle()
end

function DailyRechargeGreenRwdCell:setParticle( )	
	self.ui.m_ParticleNode:removeAllChildren()
    local plistPath = CCFileUtils:sharedFileUtils():getWritablePath() .. "dresource/skinparticle/"
    local par1 = ParticleController:call("createParticleForLua", plistPath .. "meirilibaoyouhua_lizi3.plist")
    self.ui.m_ParticleNode:addChild(par1)
end

return DailyRechargeGreenRwdCell