----------------------------
-- Author: Elex
-- Date: 2025-04-14 Monday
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
local CivilizationCarnivalView_ui = class("CivilizationCarnivalView_ui")

--#ui propertys


--#function
function CivilizationCarnivalView_ui:create(owner, viewType, paramTable)
	local ret = CivilizationCarnivalView_ui.new()
	CustomUtility:LoadUi("CivilizationCarnivalView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function CivilizationCarnivalView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "623052")
end

function CivilizationCarnivalView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivilizationCarnivalView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivilizationCarnivalView_ui:onPopupReturnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onPopupReturnClick", pSender, event)
end

function CivilizationCarnivalView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

function CivilizationCarnivalView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.civilization.Carnival.CivilizationCarnivalCell", 0, 7, "CivilizationCarnivalCell")
end

function CivilizationCarnivalView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return CivilizationCarnivalView_ui

