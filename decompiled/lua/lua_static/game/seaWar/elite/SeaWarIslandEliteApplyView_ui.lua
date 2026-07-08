----------------------------
-- Author: Elex
-- Date: 2022-04-06 Wednesday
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
local SeaWarIslandEliteApplyView_ui = class("SeaWarIslandEliteApplyView_ui")

--#ui propertys


--#function
function SeaWarIslandEliteApplyView_ui:create(owner, viewType, paramTable)
	local ret = SeaWarIslandEliteApplyView_ui.new()
	CustomUtility:LoadUi("SeaWarIslandEliteApplyView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function SeaWarIslandEliteApplyView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "80000080")
end

function SeaWarIslandEliteApplyView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SeaWarIslandEliteApplyView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SeaWarIslandEliteApplyView_ui:onClickBtnTip(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnTip", pSender, event)
end

function SeaWarIslandEliteApplyView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.seaWar.elite.SeaWarIslandEliteApplyCell", 1, 10, "SeaWarIslandEliteApplyCell")
end

function SeaWarIslandEliteApplyView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return SeaWarIslandEliteApplyView_ui

