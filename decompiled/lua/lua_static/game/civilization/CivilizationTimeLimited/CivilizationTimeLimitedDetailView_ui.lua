----------------------------
-- Author: Elex
-- Date: 2019-03-04 Monday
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
local CivilizationTimeLimitedDetailView_ui = class("CivilizationTimeLimitedDetailView_ui")

--#ui propertys


--#function
function CivilizationTimeLimitedDetailView_ui:create(owner, viewType, paramTable)
	local ret = CivilizationTimeLimitedDetailView_ui.new()
	CustomUtility:LoadUi("CivilizationTimeLimitedDetailView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CivilizationTimeLimitedDetailView_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "182107")
end

function CivilizationTimeLimitedDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationTimeLimitedDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationTimeLimitedDetailView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function CivilizationTimeLimitedDetailView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.civilization.CivilizationTimeLimited.CivilizationTimeLimitedInfoCell", 1, 30, "CivilizationTimeLimitedInfoCell")
end

function CivilizationTimeLimitedDetailView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizationTimeLimitedDetailView_ui

