----------------------------
-- Author: Elex
-- Date: 2021-04-21 Wednesday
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
local S4ChampionRecordPVPCell_ui = class("S4ChampionRecordPVPCell_ui")

--#ui propertys


--#function
function S4ChampionRecordPVPCell_ui:create(owner, viewType, paramTable)
	local ret = S4ChampionRecordPVPCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("DragonWorldCupS4ChampionRecordPVPCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function S4ChampionRecordPVPCell_ui:initLang()
end

function S4ChampionRecordPVPCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function S4ChampionRecordPVPCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function S4ChampionRecordPVPCell_ui:onLiveClickRed(pSender, event)
	ButtonSmoker:forwardFunction(self, "onLiveClickRed", pSender, event)
end

return S4ChampionRecordPVPCell_ui

