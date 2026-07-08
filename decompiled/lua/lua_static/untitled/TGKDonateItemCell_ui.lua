----------------------------
-- Author: Elex
-- Date: 2022-12-10 Saturday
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
local TGKDonateItemCell_ui = class("TGKDonateItemCell_ui")

--#ui propertys


--#function
function TGKDonateItemCell_ui:create(owner, viewType, paramTable)
	local ret = TGKDonateItemCell_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("TGKDonateItemCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function TGKDonateItemCell_ui:initLang()
end

function TGKDonateItemCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function TGKDonateItemCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return TGKDonateItemCell_ui

