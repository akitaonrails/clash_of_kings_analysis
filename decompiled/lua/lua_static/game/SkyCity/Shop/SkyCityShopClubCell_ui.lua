----------------------------
-- Author: Elex
-- Date: 2024-03-06 Wednesday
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
local SkyCityShopClubCell_ui = class("SkyCityShopClubCell_ui")

--#ui propertys


--#function
function SkyCityShopClubCell_ui:create(owner, viewType, paramTable)
	local ret = SkyCityShopClubCell_ui.new()
	CustomUtility:LoadUi("SkyCityShopClubCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyCityShopClubCell_ui:initLang()
end

function SkyCityShopClubCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyCityShopClubCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkyCityShopClubCell_ui

