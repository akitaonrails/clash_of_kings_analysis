----------------------------
-- Author: Elex
-- Date: 2021-03-12 Friday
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
local FunBuildUnlockDialog_ui = class("FunBuildUnlockDialog_ui")

--#ui propertys


--#function
function FunBuildUnlockDialog_ui:create(owner, viewType, paramTable)
	local ret = FunBuildUnlockDialog_ui.new()
	CustomUtility:LoadUi("FunBuildUnlockDialog.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function FunBuildUnlockDialog_ui:initLang()
	LabelSmoker:setText(self.m_labelTitle, "169869")
	LabelSmoker:setText(self.m_labelDesc, "169869")
end

function FunBuildUnlockDialog_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function FunBuildUnlockDialog_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return FunBuildUnlockDialog_ui

