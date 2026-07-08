----------------------------
-- Author: Elex
-- Date: 2025-04-24 Thursday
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
local KingBiographyBookCell_ui = class("KingBiographyBookCell_ui")

--#ui propertys


--#function
function KingBiographyBookCell_ui:create(owner, viewType, paramTable)
	local ret = KingBiographyBookCell_ui.new()
	CustomUtility:DoRes(519, true)
	CustomUtility:DoRes(666, true)
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("KingBiographyBookCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function KingBiographyBookCell_ui:initLang()
end

function KingBiographyBookCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function KingBiographyBookCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function KingBiographyBookCell_ui:onClickBook1(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBook1", pSender, event)
end

function KingBiographyBookCell_ui:onClickBook2(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBook2", pSender, event)
end

function KingBiographyBookCell_ui:onClickBook3(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBook3", pSender, event)
end

function KingBiographyBookCell_ui:onClickBook4(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBook4", pSender, event)
end

function KingBiographyBookCell_ui:onClickBook5(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBook5", pSender, event)
end

return KingBiographyBookCell_ui

