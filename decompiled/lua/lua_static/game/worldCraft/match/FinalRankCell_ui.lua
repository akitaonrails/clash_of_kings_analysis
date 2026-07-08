----------------------------
-- Author: Elex
-- Date: 2020-07-28 Tuesday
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
local FinalRankCell_ui = class("FinalRankCell_ui")

--#ui propertys


--#function
function FinalRankCell_ui:create(owner, viewType, paramTable)
	local ret = FinalRankCell_ui.new()
	CustomUtility:DoRes(208, true)
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("WorldCraftFinalRankCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FinalRankCell_ui:initLang()
end

function FinalRankCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FinalRankCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FinalRankCell_ui:onClickDetail(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickDetail", pSender, event)
end

return FinalRankCell_ui

