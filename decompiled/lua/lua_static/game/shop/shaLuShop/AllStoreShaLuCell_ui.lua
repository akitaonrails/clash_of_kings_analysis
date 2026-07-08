----------------------------
-- Author: Elex
-- Date: 2020-02-07 Friday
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
local AllStoreShaLuCell_ui = class("AllStoreShaLuCell_ui")

--#ui propertys


--#function
function AllStoreShaLuCell_ui:create(owner, viewType, paramTable)
	local ret = AllStoreShaLuCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("AllStoreShaLuCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllStoreShaLuCell_ui:initLang()
end

function AllStoreShaLuCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllStoreShaLuCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function AllStoreShaLuCell_ui:onBuyButtonClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onBuyButtonClick", pSender, event)
end

return AllStoreShaLuCell_ui

