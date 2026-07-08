----------------------------
-- Author: Elex
-- Date: 2019-07-09 Tuesday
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
local NationalWarKingGiftCell_ui = class("NationalWarKingGiftCell_ui")

--#ui propertys


--#function
function NationalWarKingGiftCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarKingGiftCell_ui.new()
	CustomUtility:DoRes(310, true)
	CustomUtility:LoadUi("NationalWarKingGiftCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarKingGiftCell_ui:initLang()
end

function NationalWarKingGiftCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarKingGiftCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function NationalWarKingGiftCell_ui:onNameButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onNameButtonClick", pSender, event)
end

return NationalWarKingGiftCell_ui

