----------------------------
-- Author: Elex
-- Date: 2021-05-27 Thursday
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
local HeroXLPopUpView_ui = class("HeroXLPopUpView_ui")

--#ui propertys


--#function
function HeroXLPopUpView_ui:create(owner, viewType, paramTable)
	local ret = HeroXLPopUpView_ui.new()
	CustomUtility:LoadUi("HeroXLPopUpViewForLua_v2.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroXLPopUpView_ui:initLang()
end

function HeroXLPopUpView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroXLPopUpView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroXLPopUpView_ui

