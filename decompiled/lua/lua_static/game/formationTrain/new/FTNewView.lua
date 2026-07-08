-- @Author: yanwei
-- @Date:   2020-11-20 11:20:51
-- @Last Modified by:   yanwei
-- @Last Modified time: 2020-11-23 20:11:25
-- 新的阵法UI-公共UI部分
local FTNewView = class('FTNewView', PopupBaseView)
function FTNewView:create( tabIdx )
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrain_face")
	CCLoadSprite:call("loadDynamicResourceByName", "tactical_face")
	CCLoadSprite:call("loadDynamicResourceByName", "FormationTrainNew_face")
	local view = FTNewView.new()
	Drequire("game.formationTrain.new.FTNewView_ui"):create(view, 1)
	if view:initView(tabIdx) then
		return view
	end
end

function FTNewView:initView( tabIdx )
	--适配
	if CCCommonUtilsForLua:call("checkBeIphoneX") then
		local cSize = self.ui.m_nodeContent:getContentSize()
		self.ui.m_nodeContent:setContentSize(cc.size(cSize.width, cSize.height-Cocos_iPhoneXBottomSpace))
	end
	self.m_tabIdx = tabIdx or 2
	self.m_contentViews = {} --中间显示的节点
	return true
end

function FTNewView:refreshTab(  )
	local btns = {self.ui.m_btnLuck, self.ui.m_btnMain, self.ui.m_btnBag}
	for i = 1, 3 do
		btns[i]:setEnabled(i~=self.m_tabIdx)
		local node = self.m_contentViews[i]
		if node and node:getParent() then
			node:retain()
			node:removeFromParent()
		end
	end
	local view = self.m_contentViews[self.m_tabIdx]
	if not view then
		view = self:createViewNode()
		self.ui.m_nodeContent:addChild(view)
		self.m_contentViews[self.m_tabIdx] = view
	else
		self.ui.m_nodeContent:addChild(view)
		view:release()
	end
	view:refreshView()
end

function FTNewView:createViewNode(  )
	local node = nil
	local contenSize = self.ui.m_nodeContent:getContentSize()
	if self.m_tabIdx == 1 then
		--抽卡
		node = Drequire('game.formationTrain.new.luck.FTNewLuckDrawView'):create(contenSize)
	elseif self.m_tabIdx == 2 then
		--主界面
		node = Drequire('game.formationTrain.new.main.FTNewMainView'):create(contenSize)
	elseif self.m_tabIdx == 3 then
		--背包
		node = Drequire('game.formationTrain.new.bag.FTNewBagView'):create(contenSize)
	end
	return node
end

function FTNewView:onClickLuck(  )
	self.m_tabIdx = 1
	self:refreshTab()
end

function FTNewView:onClickMain(  )
	self.m_tabIdx = 2
	self:refreshTab()
end

function FTNewView:onClickBag(  )
	self.m_tabIdx = 3
	self:refreshTab()
end

function FTNewView:onClickFAQ(  )
	FaqHelper:call("showSingleFAQ", "45301")
end

function FTNewView:onSwitchIdx(idx)
	idx = tonumber(idx) or 1
	if idx>=1 or idx<=3 then
		self.m_tabIdx = idx
		self:refreshTab()
	end
end

function FTNewView:onEnter(  )
	gNotifierCenter:listen(Events.FTNewViewSwitchIdx, self.onSwitchIdx, self)
	self:refreshTab()
end

function FTNewView:onExit(  )
	gNotifierCenter:ignoreScope(self)
	gNotifierCenter:printEvents()
end

return FTNewView