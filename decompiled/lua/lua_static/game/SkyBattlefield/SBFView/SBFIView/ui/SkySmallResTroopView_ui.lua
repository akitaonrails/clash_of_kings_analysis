----------------------------
-- Author: Elex
-- Date: 2024-07-01 Monday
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
local SkySmallResTroopView_ui = class("SkySmallResTroopView_ui")

--#ui propertys


--#function
function SkySmallResTroopView_ui:create(owner, viewType, paramTable)
	local ret = SkySmallResTroopView_ui.new()
	CustomUtility:LoadUi("SkySmallResTroopView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkySmallResTroopView_ui:initLang()
end

function SkySmallResTroopView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkySmallResTroopView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return SkySmallResTroopView_ui

