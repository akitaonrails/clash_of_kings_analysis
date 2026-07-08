----------------------------
-- Author: Elex
-- Date: 2019-04-11 Thursday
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
local COSThroneNamePanel_ui = class("COSThroneNamePanel_ui")

--#ui propertys


--#function
function COSThroneNamePanel_ui:create(owner, viewType, paramTable)
	local ret = COSThroneNamePanel_ui.new()
	CustomUtility:DoRes(0, true)
	CustomUtility:LoadUi("COSThroneNamePanel.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function COSThroneNamePanel_ui:initLang()
end

function COSThroneNamePanel_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function COSThroneNamePanel_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return COSThroneNamePanel_ui

