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
local RebateAreaDayRewardView_ui = class("RebateAreaDayRewardView_ui")

--#ui propertys


--#function
function RebateAreaDayRewardView_ui:create(owner, viewType, paramTable)
	local ret = RebateAreaDayRewardView_ui.new()
	CustomUtility:LoadUi("RebateAreaDayRewardView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function RebateAreaDayRewardView_ui:initLang()
end

function RebateAreaDayRewardView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function RebateAreaDayRewardView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function RebateAreaDayRewardView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.MillionSoldiers.MillionSoldiersCell", 1, 6, "MillionSoldiersCell")
end

function RebateAreaDayRewardView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return RebateAreaDayRewardView_ui

