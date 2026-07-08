----------------------------
-- Author: Elex
-- Date: 2021-12-20 Monday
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
local FestivalCarnivalNewCell_ui = class("FestivalCarnivalNewCell_ui")

--#ui propertys


--#function
function FestivalCarnivalNewCell_ui:create(owner, viewType, paramTable)
	local ret = FestivalCarnivalNewCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("FestivalCarnivalNewCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FestivalCarnivalNewCell_ui:initLang()
end

function FestivalCarnivalNewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FestivalCarnivalNewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function FestivalCarnivalNewCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return FestivalCarnivalNewCell_ui

