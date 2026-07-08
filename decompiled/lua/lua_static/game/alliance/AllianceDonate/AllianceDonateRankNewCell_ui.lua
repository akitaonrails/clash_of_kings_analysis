----------------------------
-- Author: Elex
-- Date: 2020-03-17 Tuesday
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
local AllianceDonateRankNewCell_ui = class("AllianceDonateRankNewCell_ui")

--#ui propertys


--#function
function AllianceDonateRankNewCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceDonateRankNewCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("AllianceDonateRankNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceDonateRankNewCell_ui:initLang()
end

function AllianceDonateRankNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceDonateRankNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceDonateRankNewCell_ui

