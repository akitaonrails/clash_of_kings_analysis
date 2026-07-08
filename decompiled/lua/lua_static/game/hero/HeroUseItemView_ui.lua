----------------------------
-- Author: Elex
-- Date: 2025-09-12 Friday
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
local HeroUseItemView_ui = class("HeroUseItemView_ui")

--#ui propertys


--#function
function HeroUseItemView_ui:create(owner, viewType, paramTable)
	local ret = HeroUseItemView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("HeroUseItemView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroUseItemView_ui:initLang()
end

function HeroUseItemView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroUseItemView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return HeroUseItemView_ui

