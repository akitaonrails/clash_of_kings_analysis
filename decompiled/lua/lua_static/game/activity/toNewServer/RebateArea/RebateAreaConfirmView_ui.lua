----------------------------
-- Author: Elex
-- Date: 2020-11-04 Wednesday
----------------------------

--#pre
local Drequire = Drequire
local Dprint = Dprint

local CustomUtility = Drequire("Editor.CustomUtility")
local ButtonSmoker = Drequire("Editor.ButtonSmoker")
local TableViewSmoker = Drequire("Editor.TableViewSmoker")
local LabelSmoker = Drequire("Editor.LabelSmoker")
local MarqueeSmoker = Drequire("Editor.MarqueeSmoker")
local NodeSmoker = Drequire("Editor.NodeSmoker")
local ParticleSmoker = Drequire("Editor.ParticleSmoker")
local GroupSmoker = Drequire("Editor.GroupSmoker")

--#class
local RebateAreaConfirmView_ui = class("RebateAreaConfirmView_ui")

--#ui propertys


--#function
function RebateAreaConfirmView_ui:create(owner, viewType, paramTable)
	local ret = RebateAreaConfirmView_ui.new()
	CustomUtility:LoadUi("RebateAreaConfirmView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RebateAreaConfirmView_ui:initLang()
	LabelSmoker:setText(self.m_lbTitle, "45005691")
	LabelSmoker:setText(self.m_lbBind, "105295")
	ButtonSmoker:setText(self.m_btnBind, "105231")
end

function RebateAreaConfirmView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RebateAreaConfirmView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RebateAreaConfirmView_ui:onClickBtnGet(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGet", pSender, event)
end

function RebateAreaConfirmView_ui:onClickBtnBind(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBind", pSender, event)
end

function RebateAreaConfirmView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.FestivalActivities.FestivalActivitiesRewardCell", 0, 10, "FestivalActivitiesRewardCell")
end

function RebateAreaConfirmView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RebateAreaConfirmView_ui

