----------------------------
-- Author: Elex
-- Date: 2025-07-17 Thursday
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
local KingBiographyCell_ui = class("KingBiographyCell_ui")

--#ui propertys


--#function
function KingBiographyCell_ui:create(owner, viewType, paramTable)
	local ret = KingBiographyCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingBiographyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingBiographyCell_ui:initLang()
end

function KingBiographyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingBiographyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingBiographyCell_ui:onClickCell(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCell", pSender, event)
end

function KingBiographyCell_ui:onClickCell(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCell", pSender, event)
end

function KingBiographyCell_ui:onClickCell(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickCell", pSender, event)
end

return KingBiographyCell_ui

