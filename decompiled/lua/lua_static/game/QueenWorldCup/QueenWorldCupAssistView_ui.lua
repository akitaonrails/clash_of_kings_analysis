----------------------------
-- Author: Elex
-- Date: 2019-09-19 Thursday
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
local QueenWorldCupAssistView_ui = class("QueenWorldCupAssistView_ui")

--#ui propertys


--#function
function QueenWorldCupAssistView_ui:create(owner, viewType, paramTable)
	local ret = QueenWorldCupAssistView_ui.new()
	CustomUtility:LoadUi("QueenWorldCupAssistView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function QueenWorldCupAssistView_ui:initLang()
	LabelSmoker:setText(self.m_lblNoContentDes, "2000446")
end

function QueenWorldCupAssistView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function QueenWorldCupAssistView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function QueenWorldCupAssistView_ui:onClickSearchTeam(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSearchTeam", pSender, event)
end

function QueenWorldCupAssistView_ui:bottomBlockClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "bottomBlockClick", pSender, event)
end

function QueenWorldCupAssistView_ui:onClickOperation(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickOperation", pSender, event)
end

function QueenWorldCupAssistView_ui:initTableView()
	TableViewSmoker:createView(self, "m_contentTableView", "game.QueenWorldCup.QueenWorldCupTeamMemberInfoCell", 1, 4, "QueenWorldCupTeamMemberInfoCell")
end

function QueenWorldCupAssistView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return QueenWorldCupAssistView_ui

