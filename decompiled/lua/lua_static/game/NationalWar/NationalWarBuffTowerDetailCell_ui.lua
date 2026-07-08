----------------------------
-- Author: Elex
-- Date: 2019-05-29 Wednesday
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
local NationalWarBuffTowerDetailCell_ui = class("NationalWarBuffTowerDetailCell_ui")

--#ui propertys


--#function
function NationalWarBuffTowerDetailCell_ui:create(owner, viewType, paramTable)
	local ret = NationalWarBuffTowerDetailCell_ui.new()
	CustomUtility:DoRes(7, true)
	CustomUtility:LoadUi("NationalWarBuffTowerDetailCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NationalWarBuffTowerDetailCell_ui:initLang()
end

function NationalWarBuffTowerDetailCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NationalWarBuffTowerDetailCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NationalWarBuffTowerDetailCell_ui

