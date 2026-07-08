----------------------------
-- Author: Elex
-- Date: 2020-01-09 Thursday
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
local AllianceActiveRankPlayerCell_ui = class("AllianceActiveRankPlayerCell_ui")

--#ui propertys


--#function
function AllianceActiveRankPlayerCell_ui:create(owner, viewType, paramTable)
	local ret = AllianceActiveRankPlayerCell_ui.new()
	CustomUtility:DoRes(11, true)
	CustomUtility:LoadUi("AllianceActiveRankPlayerCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceActiveRankPlayerCell_ui:initLang()
end

function AllianceActiveRankPlayerCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceActiveRankPlayerCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllianceActiveRankPlayerCell_ui:onClickPicBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickPicBtn", pSender, event)
end

return AllianceActiveRankPlayerCell_ui

