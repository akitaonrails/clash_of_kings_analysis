----------------------------
-- Author: Elex
-- Date: 2021-03-25 Thursday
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
local MedalShowView_ui = class("MedalShowView_ui")

--#ui propertys


--#function
function MedalShowView_ui:create(owner, viewType, paramTable)
	local ret = MedalShowView_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("MedalShowView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MedalShowView_ui:initLang()
	LabelSmoker:setText(self.m_topTitle, "137402")
	LabelSmoker:setText(self.m_noMedalLable, "113987")
end

function MedalShowView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MedalShowView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MedalShowView_ui

