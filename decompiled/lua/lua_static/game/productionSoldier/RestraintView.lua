-- @Author: yanwei
-- @Date:   2020-10-12 16:21:19
-- @Last Modified by:   haoyanwei
-- @Last Modified time: 2020-10-22 15:34:22
-- 兵种克制
local RestraintView = class('RestraintView', PopupBaseView)

function RestraintView:create(  )
	local view = RestraintView.new()
	CCLoadSprite:call("loadDynamicResourceByName", "restraint_face")
	Drequire("game.productionSoldier.RestraintView_ui"):create(view)
	if view:initView() then
		return view
	end
end

function RestraintView:initView(  )
	self.tabIdx = 1
	self:refreshTab()

	return true
end

function RestraintView:refreshTab(  )
	local btns = {self.ui.m_btnBase, self.ui.m_btnAdvanced}
	local contents = {self.ui.m_nodeBase, self.ui.m_nodeAdvanced}
	for i,btn in ipairs(btns) do
		btn:setEnabled(self.tabIdx ~= i)
		contents[i]:setVisible(self.tabIdx == i)
	end
end

function RestraintView:onExplane( dialog )
	local view = Drequire("game.FestivalActivities.FestivalActivitiesExplainView"):create(dialog)
  	PopupViewController:addPopupView(view)
end

function RestraintView:onClickExplFront(  )
	-- 前排
	self:onExplane(getLang('6000115'))
end

function RestraintView:onClickExplOut( ... )
	-- 输出
	self:onExplane(getLang('6000117'))
end

function RestraintView:onClickExplDefine( ... )
	-- 守城
	self:onExplane(getLang('6000116'))
end

function RestraintView:onClickBack(  )
	self:call("closeSelf")
end

function RestraintView:onClickBase(  )
	self.tabIdx = 1
	self:refreshTab()
end

function RestraintView:onClickAdvanced(  )
	self.tabIdx = 2
	self:refreshTab()
end

return RestraintView