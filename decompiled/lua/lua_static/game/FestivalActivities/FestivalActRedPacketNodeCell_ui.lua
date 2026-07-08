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
local FestivalActRedPacketNodeCell_ui = class("FestivalActRedPacketNodeCell_ui")

--#ui propertys


--#function
function FestivalActRedPacketNodeCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalActRedPacketNodeCell_ui.new()
	CustomUtility:LoadUi("FestivalActRedPacketNodeCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActRedPacketNodeCell_ui:initLang()
end

function FestivalActRedPacketNodeCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActRedPacketNodeCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActRedPacketNodeCell_ui:onClickSendBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSendBtn", pSender, event)
end

return FestivalActRedPacketNodeCell_ui

