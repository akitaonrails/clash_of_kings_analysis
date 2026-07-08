----------------------------
-- Author: Elex
-- Date: 2022-01-05 Wednesday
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
local FestivalActRedPacketNewNode_ui = class("FestivalActRedPacketNewNode_ui")

--#ui propertys


--#function
function FestivalActRedPacketNewNode_ui:create(owner, viewType, paramTable)
	local ret = FestivalActRedPacketNewNode_ui.new()
	CustomUtility:LoadUi("FestivalActRedPacketNewNode.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	if owner ~= nil and "function" == type(owner.initTableViewByOwner) then
		owner:initTableViewByOwner()
	else
		ret:initTableView()
	end
	return ret
end

function FestivalActRedPacketNewNode_ui:initLang()
	ButtonSmoker:setText(self.m_btnRefresh, "650496")
end

function FestivalActRedPacketNewNode_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActRedPacketNewNode_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActRedPacketNewNode_ui:onBtnRankClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBtnRankClick", pSender, event)
end

function FestivalActRedPacketNewNode_ui:onClickRefresh(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickRefresh", pSender, event)
end

function FestivalActRedPacketNewNode_ui:onClickDetailBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetailBtn", pSender, event)
end

function FestivalActRedPacketNewNode_ui:initTableView()
	TableViewSmoker:createView(self, "m_tableView", "game.FestivalActivities.FestivalActRedPacketNodeCell", 0, 3, "FestivalActRedPacketNodeCell")
end

function FestivalActRedPacketNewNode_ui:setTableViewDataSource(tvName, data)
	TableViewSmoker:refreshTableView(self, tvName, data)
end

return FestivalActRedPacketNewNode_ui

