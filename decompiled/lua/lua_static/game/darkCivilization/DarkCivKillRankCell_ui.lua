----------------------------
-- Author: Elex
-- Date: 2020-04-30 Thursday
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
local DarkCivKillRankCell_ui = class("DarkCivKillRankCell_ui")

--#ui propertys


--#function
function DarkCivKillRankCell_ui:create(owner, viewType, paramTable)
	local ret = DarkCivKillRankCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("DarkCivKillRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DarkCivKillRankCell_ui:initLang()
end

function DarkCivKillRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DarkCivKillRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function DarkCivKillRankCell_ui:onClickHead(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickHead", pSender, event)
end

function DarkCivKillRankCell_ui:onRewardButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onRewardButtonClick", pSender, event)
end

return DarkCivKillRankCell_ui

