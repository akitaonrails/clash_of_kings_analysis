----------------------------
-- Author: Elex
-- Date: 2019-08-23 Friday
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
local FestivalActRedPacketRankView_ui = class("FestivalActRedPacketRankView_ui")

--#ui propertys


--#function
function FestivalActRedPacketRankView_ui:create(owner, viewType, paramTable)
	local ret = FestivalActRedPacketRankView_ui.new()
	CustomUtility:LoadUi("FestivalActRedPacketRankView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalActRedPacketRankView_ui:initLang()
	LabelSmoker:setText(self.m_titleTxt, "650506")
end

function FestivalActRedPacketRankView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalActRedPacketRankView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalActRedPacketRankView_ui:onClickBtnBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnBack", pSender, event)
end

return FestivalActRedPacketRankView_ui

