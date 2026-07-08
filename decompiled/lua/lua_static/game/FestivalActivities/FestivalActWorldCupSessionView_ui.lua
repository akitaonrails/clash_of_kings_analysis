----------------------------
-- Author: Elex
-- Date: 2020-03-03 Tuesday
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
local FestivalActWorldCupSessionView_ui = class("FestivalActWorldCupSessionView_ui")

--#ui propertys


--#function
function FestivalActWorldCupSessionView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActWorldCupSessionView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("FestivalActWorldCupSessionView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActWorldCupSessionView_ui:initLang()
	LabelSmoker:setText(self.m_Title, "670806")
	LabelSmoker:setText(self.m_pLabelTTF45, "670807")
	LabelSmoker:setText(self.m_labelTitle, "102271")
end

function FestivalActWorldCupSessionView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActWorldCupSessionView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActWorldCupSessionView_ui:onClickBtnClose(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnClose", pSender, event)
end

function FestivalActWorldCupSessionView_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.FestivalActWorldCupSessionCell", 1, 5, "FestivalActWorldCupSessionCell")
end

function FestivalActWorldCupSessionView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActWorldCupSessionView_ui

