----------------------------
-- Author: Elex
-- Date: 2022-09-28 Wednesday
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
local ftestview_ui = class("ftestview_ui")

--#ui propertys


--#function
function ftestview_ui:create(owner, viewType, paramTable)
	local ret = ftestview_ui.new()
	CustomUtility:LoadUi("ftestview.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function ftestview_ui:initLang()
end

function ftestview_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function ftestview_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function ftestview_ui:onTagButton2Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "", pSender, event)
end

return ftestview_ui

