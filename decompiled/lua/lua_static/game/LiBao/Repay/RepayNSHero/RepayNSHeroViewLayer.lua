-- @Author:fenghaibin 
-- @Date: 2021-06-11
-- @Description: 新服累充英雄向 主页面layer

local superClass = Drequire("game.LiBao.Repay.RepayViewEx")
local RepayNSHeroViewLayer = class("RepayNSHeroViewLayer",superClass)

function RepayNSHeroViewLayer:create(actId)
    local view = RepayNSHeroViewLayer.new()
    view.m_actId = actId
	if view:initView() == false then
		return nil
	end
  	return view
end

function RepayNSHeroViewLayer:initView()
    superClass.initView(self)
    self.m_bottomNode:setVisible(false)
    self.m_helpBtn:setVisible(false)

    local sprBg = utils.getSafeSprite("RepayNSHero_head.png", "BG_leichong_head.png")
    self.m_nodeHeaderPic:removeAllChildren()
    sprBg:setAnchorPoint(0.5,0)
    self.m_nodeHeaderPic:addChild(sprBg)

    self.m_animShow:setVisible(false)
    self.m_nodeHeaderPicOld:setVisible(false)

    return true
end

function RepayNSHeroViewLayer:getMgrIns()
	local mgrIns = self.m_mgrIns
	if not mgrIns then
        mgrIns = require("game.LiBao.Repay.RepayNSHero.RepayNSHeroMgr").getInstance()
		self.m_mgrIns = mgrIns
	end
	return mgrIns
end

function RepayNSHeroViewLayer:showSkin(isShow)
    local exchangeData = self:getMgrIns():getCurLibaoData()
    if table.isNilOrEmpty(exchangeData) then
        local ts = self.m_rewardListNode:getContentSize()
        self.m_rewardListNode:setContentSize(cc.size(ts.width,ts.height + 115))
        self.m_nodeRwdBg:setPreferredSize(cc.size(ts.width,ts.height + 125))
    end
end

return RepayNSHeroViewLayer