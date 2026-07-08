----------------------------
-- Author: Elex
-- Date: 2020-04-21 Tuesday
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
local StrongestLordEventView_ui = class("StrongestLordEventView_ui")

--#ui propertys


--#function
function StrongestLordEventView_ui:create(owner, viewType, paramTable)
	local ret = StrongestLordEventView_ui.new()
	CustomUtility:LoadUi("StrongestLordEventView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function StrongestLordEventView_ui:initLang()
end

function StrongestLordEventView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function StrongestLordEventView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function StrongestLordEventView_ui:onCloseBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseBtnClick", pSender, event)
end

function StrongestLordEventView_ui:initTableView()
	TableViewSmoker:createView(self, "m_listTableView", "game.WelfareIntegrate.StrongestLord.StrongestLordEventCell", 1, 11, "StrongestLordEventCell")
end

function StrongestLordEventView_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return StrongestLordEventView_ui

