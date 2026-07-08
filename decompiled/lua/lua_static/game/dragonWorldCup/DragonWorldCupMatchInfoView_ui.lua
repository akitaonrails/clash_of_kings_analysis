----------------------------
-- Author: Elex
-- Date: 2021-04-28 Wednesday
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
local DragonWorldCupMatchInfoView_ui = class("DragonWorldCupMatchInfoView_ui")

--#ui propertys


--#function
function DragonWorldCupMatchInfoView_ui:create(owner, viewType, paramTable)
	local ret = DragonWorldCupMatchInfoView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(512, true)
	CustomUtility:LoadUi("DragonWorldCupMatchInfoView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function DragonWorldCupMatchInfoView_ui:initLang()
end

function DragonWorldCupMatchInfoView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function DragonWorldCupMatchInfoView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return DragonWorldCupMatchInfoView_ui

