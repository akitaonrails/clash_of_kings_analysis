----------------------------
-- Author: Elex
-- Date: 2020-10-13 Tuesday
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
local FestivalActMatchTip_ui = class("FestivalActMatchTip_ui")

--#ui propertys


--#function
function FestivalActMatchTip_ui:create(owner, viewType, paramTable)
	local ret = FestivalActMatchTip_ui.new()
	CustomUtility:LoadUi("FestivalActMatchTip.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActMatchTip_ui:initLang()
	LabelSmoker:setText(self.m_titleTTF, "650317")
end

function FestivalActMatchTip_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActMatchTip_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActMatchTip_ui:onCloseButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCloseButtonClick", pSender, event)
end

function FestivalActMatchTip_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.FestivalActMatchTipCell", 1, 10, "FestivalActMatchTipCell")
end

function FestivalActMatchTip_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActMatchTip_ui

