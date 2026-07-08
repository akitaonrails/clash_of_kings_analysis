-- @Author: tangwen
-- @Date:   2019-06-03 16:14:07
-- @Last Modified by:   tangwen
-- @Last Modified time: 2019-11-22 16:35:40
local BasinItem = class("BasinItem", cc.Node)

BasinItem.__index = BasinItem

function BasinItem:ctor()
end
   

function BasinItem:create(itemInfo)
    local view = BasinItem.new()
    Drequire("game.activity.GoldBasin.BasinItem_ui"):create(view, 0)
    if view:initView(itemInfo) then return view end
end
function BasinItem:onEnter()

end

function BasinItem:onExit()
  
end

function BasinItem:onCleanup()
	if not self.m_cleanUse then
		self.m_cleanUse = true
		self.m_clickEvent:removeAll()
	end
end

function BasinItem:showIdle(  )
	self:tryCleanActionByTag(self.m_idleActTag)


	local act = utils.getUpDownAction(0,0,5)
	act:setTag(self.m_idleActTag)
	self.ui.m_rootNode:runAction(act)
end

function BasinItem:tryCleanActionByTag( tag )
	if self.ui.m_rootNode:getActionByTag(tag) then
		self.ui.m_rootNode:stopActionByTag(tag)
	end
end

function BasinItem:initView(itemInfo)
	self.m_itemInfo = itemInfo
	self.m_idleActTag = 1
	self.m_clickEvent = utils.getEventClass():new()

	local goods_type = itemInfo.goodsType == "1" and RewardTypeConfig.R_GOODS or
					itemInfo.goodsType == "2" and RewardTypeConfig.R_EQUIP or 
					RewardTypeConfig.R_DRAGON_SKILL_ID
	-- blankFrame.png
	local goods_icon = utils.makeGoodsIcon(itemInfo.goods_id or itemInfo.goodsId,itemInfo.goods_num,goods_type,{"blankFrame.png",
        94,1,{cc.c3b(255, 255, 255),20} })
	self.ui.m_iconNode:addChild(goods_icon)

	local icon_bg = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
	icon_bg:setSpriteFrame(CCLoadSprite:call("getSF", "blankFrame.png"))


	local numTxt = goods_icon.m_nameTxt
	if numTxt then
		numTxt:setAnchorPoint(cc.p(0.5,0))
		local pos_y = self.ui.m_iconNode:getPositionY()
		numTxt:setPosition(cc.p(0, pos_y - 85))
	end
	-- local goods_icon = CCCommonUtilsForLua:call("getPropByIdGroup","goods",itemInfo.goods_id,"icon")..".png"
	-- local img = utils.getSafeSprite(goods_icon,"equip_dis_wenhao.png")
	-- self.ui.m_iconNode:addChild(img)

	-- self.ui.m_numTxt:setString(itemInfo.goods_num)

	self.ui.m_itemBtn:setTouchEnabled(true)
	self.ui.m_itemBtn:setSwallowsTouches(false)
	-- self.ui.m_itemBtn:setEnabled(false)

	local del = math.random(1,40000) / 10000
	self:runAction(utils.getDelayAction(del,function (  )
		self:showIdle()	
	end))
	
	self:createShine()
    return true
end

function BasinItem:getClickEvent(  )
	return self.m_clickEvent
end

function BasinItem:getItemInfo(  )
	return self.m_itemInfo
end

function BasinItem:onItemClick(pSender, event)
	self.m_clickEvent:emit()
	-- local tc = self.m_itemInfo and self.m_itemInfo.uiIns.m_circleComp:
end

function BasinItem:createShine(  )
	if self.m_itemInfo and self.m_itemInfo.lighten == "1" then
		local particleNode = cc.Node:create()
		local PaticleEff = ParticleController:call("createParticle", "Upgradegift4_0")--1 紫色 2 蓝色 3金色 4 小
	    PaticleEff:setPosition(cc.p(0,0))
	    particleNode:addChild(PaticleEff)
	    local PaticleEff2 = ParticleController:call("createParticle", "Upgradegift4_1")
	    PaticleEff2:setPosition(cc.p(0,0))
	    particleNode:addChild(PaticleEff2)
	    self:addChild(particleNode)
    end
end

return BasinItem