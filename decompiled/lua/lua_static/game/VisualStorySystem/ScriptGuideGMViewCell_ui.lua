----------------------------
-- Author: Elex
-- Date: 2023-05-06 Saturday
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
local ScriptGuideGMViewCell_ui = class("ScriptGuideGMViewCell_ui")

--#ui propertys


--#function
function ScriptGuideGMViewCell_ui:create(owner, viewType, paramTable)
	local ret = ScriptGuideGMViewCell_ui.new()
	CustomUtility:LoadUi("ScriptGuideGMViewCelll.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ScriptGuideGMViewCell_ui:initLang()
end

function ScriptGuideGMViewCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ScriptGuideGMViewCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ScriptGuideGMViewCell_ui:onCopy(pSender, event)
	ButtonSmoker:forwardFunction(self, "onCopy", pSender, event)
end

return ScriptGuideGMViewCell_ui

