-- @Author:fenghaibin 
-- @Date: 2020-03-04
-- @Description: 幸运轮盘节点Cell
local LuckyRouletteCell = class("LuckyRouletteCell", cc.Node)

function LuckyRouletteCell:ctor(data, isShowChoose)
	self.m_discountRate = 0

	utils.loadCCB( self, "ccbi/LuckyRouletteCell" )
	self.ctl = require("game.activity.LuckyRoulette.LuckyRouletteController").getInstance()
	self.m_isShowChoose = isShowChoose
	self:refreshData(data)
	self:initAnimAndParticle()
	self:setAnimShow(false)
end

function LuckyRouletteCell:initAnimAndParticle( )
	self.animaObj = utils.createSpine( 'LuckyRoulette_face', 'animation' )
	if self.animaObj then
		self.animaObj:setScale( 1.5 )
		self.m_animNode:addChild(self.animaObj)
	end

	if self.m_isShowChoose then
		local _params = {}
		_params.tblParticles ={"DragonCristal_4_0.plist","DragonCristal_4_1.plist","DragonCristal_4_2.plist"}
		_params.tblPositions = {cc.p(0,0),cc.p(0,0),cc.p(0,0)}
		_params.isCreateNewParNode = true
		_params.scale = 1
		self.m_particle:addChild(createParticlesNode(_params))
	end
end

function LuckyRouletteCell:setAnimShow( isShow )
	if self.animaObj then
		self.animaObj:setVisible( isShow )
	end
end

function LuckyRouletteCell:tryCleanIcon(  )
	if self.m_curIcon then
		self.m_curIcon:removeFromParentAndCleanup( true )
		self.m_curIcon = nil
	end
end

function LuckyRouletteCell:refreshData( data )
	self:tryCleanIcon()
	self.m_info = data
	if self.m_isShowChoose then
		self.m_bgSprite:setVisible(false)
	else
		self.m_chooseBtn:setSwallowsTouches(false)
	end
	if table.isNilOrEmpty( data ) then
		return
	end
	local item_cp = utils.getExtendClass( 'itemComponent' ):create(nil,data.goodsType)
	local goods_type = item_cp:getRewardType()
	local goods_icon = utils.makeGoodsIcon(data.goodsId,data.goodsNum,goods_type,{"blankFrame.png",
        94,1,{cc.c3b(255, 255, 255),20} })
	self.m_curIcon = goods_icon
	goods_icon.m_icong_bg:setVisible( false )
	local tb = goods_icon.m_sprNode:getChildByTag(GOODS_BG_TAG)
	if tb then
		tb:setVisible( false )
	end
	self.m_PlusIcon:setVisible( false )
	self.m_iconRoot:removeAllChildren()
	self.m_iconRoot:addChild(goods_icon)
end

function LuckyRouletteCell:setRotationFunc( degree )
	self:setRotation(degree)
	if self.m_curIcon then
		self.m_curIcon:setRotation(- degree)
	end
end

function LuckyRouletteCell:setRotationIcon( degree )
	if self.m_curIcon then
		self.m_curIcon:setRotation(degree)
		self.m_iconDegree = degree
	end
end

function LuckyRouletteCell:resetIconDegree()
	if self.m_iconDegree then
		self.m_curIcon:setRotation(self.m_iconDegree)
	end
end

function LuckyRouletteCell:onChooseBtn( )
	-- if table.isNilOrEmpty( self.m_info ) then
	if self.m_isShowChoose then
		local function callback( id )
			self.ctl:requestSwitchRwd(id)
		end
		local viewClass = Drequire("game.activity.LuckyRoulette.LuckyRouletteChooseView")
		local view = viewClass:create(self.ctl:getSwitchArray(),self.ctl.m_curData.switchId,callback)
		PopupViewController:addPopupView(view)
	end
end

return LuckyRouletteCell