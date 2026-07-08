----------------------------
-- Author: Elex
-- Date: 2021-12-27 Monday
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
local HeroAwakePropertyCell_ui = class("HeroAwakePropertyCell_ui")

--#ui propertys


--#function
function HeroAwakePropertyCell_ui:create(owner, viewType, paramTable)
	local ret = HeroAwakePropertyCell_ui.new()
	CustomUtility:LoadUi("HeroAwakePropertyCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function HeroAwakePropertyCell_ui:initLang()
end

function HeroAwakePropertyCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function HeroAwakePropertyCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function HeroAwakePropertyCell_ui:onClickGoTo(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickGoTo", pSender, event)
end

return HeroAwakePropertyCell_ui

