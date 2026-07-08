----------------------------
-- Author: Elex
-- Date: 2017-10-16 Monday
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
local LibaoCommonActivityView_ui = class("LibaoCommonActivityView_ui")

--#ui propertys


--#function
function LibaoCommonActivityView_ui:create(owner, viewType)
	local ret = LibaoCommonActivityView_ui.new()
	CustomUtility:LoadUi("LibaoCommonActivityView.ccbi", ret, owner, true, viewType)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function LibaoCommonActivityView_ui:initLang()
end

function LibaoCommonActivityView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function LibaoCommonActivityView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return LibaoCommonActivityView_ui

