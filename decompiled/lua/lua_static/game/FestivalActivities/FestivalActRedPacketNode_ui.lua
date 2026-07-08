----------------------------
-- Author: Elex
-- Date: 2019-10-25 Friday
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
local FestivalActRedPacketNode_ui = class("FestivalActRedPacketNode_ui")

--#ui propertys


--#function
function FestivalActRedPacketNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActRedPacketNode_ui.new()
	CustomUtility:LoadUi("FestivalActRedPacketNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActRedPacketNode_ui:initLang()
	ButtonSmoker:setText(self.m_btnRefresh, "650496")
end

function FestivalActRedPacketNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActRedPacketNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActRedPacketNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActRedPacketNode_ui:onBtnRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRankClick", pSender, event)
end

function FestivalActRedPacketNode_ui:onClickRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefresh", pSender, event)
end

function FestivalActRedPacketNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.FestivalActRedPacketNodeCell", 0, 3, "FestivalActRedPacketNodeCell")
end

function FestivalActRedPacketNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActRedPacketNode_ui

