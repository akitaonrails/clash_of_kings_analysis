----------------------------
-- Author: Elex
-- Date: 2023-07-25 Tuesday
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
local FactionOverviewLayer_ui = class("FactionOverviewLayer_ui")

--#ui propertys


--#function
function FactionOverviewLayer_ui:create(owner, viewType, paramTable)
	local ret = FactionOverviewLayer_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(513, true)
	CustomUtility:LoadUi("FactionOverviewLayer.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FactionOverviewLayer_ui:initLang()
end

function FactionOverviewLayer_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FactionOverviewLayer_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FactionOverviewLayer_ui:onClickFabulous(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickFabulous", pSender, event)
end

function FactionOverviewLayer_ui:onClickGoList(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoList", pSender, event)
end

function FactionOverviewLayer_ui:onBtnKingRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnKingRwd", pSender, event)
end

function FactionOverviewLayer_ui:onBtnGiveRwd(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnGiveRwd", pSender, event)
end

function FactionOverviewLayer_ui:onBtnRank(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRank", pSender, event)
end

function FactionOverviewLayer_ui:onBtnPre(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnPre", pSender, event)
end

function FactionOverviewLayer_ui:onBtnNext(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnNext", pSender, event)
end

function FactionOverviewLayer_ui:onNavigatorLeft(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNavigatorLeft", pSender, event)
end

function FactionOverviewLayer_ui:onNavigatorRight(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNavigatorRight", pSender, event)
end

function FactionOverviewLayer_ui:initTableView()
	TableViewSmoker:createView(self, "m_listView", "untitled.AllianceWarHeadCell", 0, 5, "FactionOverviewCell")
end

function FactionOverviewLayer_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FactionOverviewLayer_ui

