----------------------------
-- Author: Elex
-- Date: 2023-06-01 Thursday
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
local AllianceTipsWithPicView_ui = class("AllianceTipsWithPicView_ui")

--#ui propertys


--#function
function AllianceTipsWithPicView_ui:create(owner, viewType, paramTable)
	local ret = AllianceTipsWithPicView_ui.new()
	CustomUtility:LoadUi("AllianceTipsWithPicView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AllianceTipsWithPicView_ui:initLang()
end

function AllianceTipsWithPicView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AllianceTipsWithPicView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AllianceTipsWithPicView_ui

