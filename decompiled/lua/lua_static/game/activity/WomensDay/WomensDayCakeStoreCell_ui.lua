----------------------------
-- Author: Elex
-- Date: 2019-02-12 Tuesday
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
local WomensDayCakeStoreCell_ui = class("WomensDayCakeStoreCell_ui")

--#ui propertys


--#function
function WomensDayCakeStoreCell_ui:create(owner, viewType, paramTable)
	local ret = WomensDayCakeStoreCell_ui.new()
	CustomUtility:LoadUi("WomensDayCakeStoreCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function WomensDayCakeStoreCell_ui:initLang()
end

function WomensDayCakeStoreCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function WomensDayCakeStoreCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return WomensDayCakeStoreCell_ui

