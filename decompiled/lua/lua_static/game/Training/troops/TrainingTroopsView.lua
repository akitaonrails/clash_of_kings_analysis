--[[ 
	军团降临限时活动
	2019.1.10	Awen
 ]]
local TrainingTroopsView = class("TrainingTroopsView",
	function() 
		return PopupBaseView:create()
	end
)

local TrainingTroopsCtl = require('game.Training.troops.TrainingTroopsController').getInstance()

function TrainingTroopsView.create()
	local view = TrainingTroopsView.new()
	Drequire("game.Training.troops.TrainingTroopsView_ui"):create(view, 1)
	if view:initView() then
		return view
	end
end

function TrainingTroopsView:initView()
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local _height = 10
		self.ui.m_nodeActive:setContentSize(cc.size(self.ui.m_nodeActive:getContentSize().width, self.ui.m_nodeActive:getContentSize().height - _height))
		self.ui.m_nodeActive:setPositionY(self.ui.m_nodeActive:getPositionY() - _height)
	end
	self:onClickBtnActive()
	return true
end

function TrainingTroopsView:onEnter()
end

function TrainingTroopsView:onExit()
end

-- 点击限时活动
function TrainingTroopsView:onClickBtnActive()
	self.ui.m_btnActive:setEnabled(false)
	self.ui.m_btnGlobal:setEnabled(true)
	self.ui.m_btnLocal:setEnabled(true)

	self.ui.m_nodeActive:setVisible(true)
	self.ui.m_nodeGlobal:setVisible(false)
	self.ui.m_nodeLocal:setVisible(false)

	if self.ui.m_nodeActive:getChildrenCount() == 0 then
		local _scrollSize = self.ui.m_nodeActive:getContentSize()
		local _scrollView = cc.ScrollView:create()
		_scrollView:setViewSize(_scrollSize)
		_scrollView:setDirection(kCCScrollViewDirectionVertical)
		self.ui.m_nodeActive:addChild(_scrollView)
	
		local _node = Drequire("game.Training.troops.TrainingTroopsActiveLayer").create()
		local _nodeHeight = _node:getContentSize().height
		_scrollView:addChild(_node)
		_scrollView:setContentSize(cc.size(_scrollSize.width, _nodeHeight))
		_scrollView:setContentOffset(cc.p(0, _scrollSize.height - _nodeHeight))
		_scrollView:setTouchEnabled(_scrollSize.height < _nodeHeight)
	end
	TrainingTroopsCtl:reqInfo()
end

-- 点击全服排名
function TrainingTroopsView:onClickBtnGlobal()
	self.ui.m_btnActive:setEnabled(true)
	self.ui.m_btnGlobal:setEnabled(false)
	self.ui.m_btnLocal:setEnabled(true)

	self.ui.m_nodeActive:setVisible(false)
	self.ui.m_nodeGlobal:setVisible(true)
	self.ui.m_nodeLocal:setVisible(false)

	local winSize = self.ui.m_nodeGlobal:getContentSize()
	local node = Drequire("game.Training.troops.TrainingTroopsRankView"):create(2, winSize)	--2：全服排行
	node:setPosition(cc.p(0, winSize.height - node:getContentSize().height))
	self.ui.m_nodeGlobal:removeAllChildren()
	self.ui.m_nodeGlobal:addChild(node)
end

-- 点击本服排名
function TrainingTroopsView:onClickBtnLocal()
	self.ui.m_btnActive:setEnabled(true)
	self.ui.m_btnGlobal:setEnabled(true)
	self.ui.m_btnLocal:setEnabled(false)

	self.ui.m_nodeActive:setVisible(false)
	self.ui.m_nodeGlobal:setVisible(false)
	self.ui.m_nodeLocal:setVisible(true)

	local winSize = self.ui.m_nodeLocal:getContentSize()
	local node = Drequire("game.Training.troops.TrainingTroopsRankView"):create(1, winSize)	--1：本服排行
	node:setPosition(cc.p(0, winSize.height - node:getContentSize().height))
	self.ui.m_nodeLocal:removeAllChildren()
	self.ui.m_nodeLocal:addChild(node)
end

-- 打开帮助
function TrainingTroopsView:onClickBtnHelp(  )
	Dprint("TrainingTroopsView:onClickBtnHelp 57182")
	-- 57182  训兵排行榜
	FaqHelper:call("showSingleFAQ", "57182")
end
return TrainingTroopsView