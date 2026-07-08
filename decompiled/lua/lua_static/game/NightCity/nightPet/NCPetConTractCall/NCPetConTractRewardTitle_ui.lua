----------------------------
-- Author: Elex
-- Date: 2026-05-28 Thursday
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
local NCPetConTractRewardTitle_ui = class("NCPetConTractRewardTitle_ui")

--#ui propertys


--#function
function NCPetConTractRewardTitle_ui:create(owner, viewType, paramTable)
	local ret = NCPetConTractRewardTitle_ui.new()
	CustomUtility:LoadUi("NCPetConTractRewardTitle.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function NCPetConTractRewardTitle_ui:initLang()
end

function NCPetConTractRewardTitle_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function NCPetConTractRewardTitle_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return NCPetConTractRewardTitle_ui

