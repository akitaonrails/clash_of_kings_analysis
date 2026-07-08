----------------------------
-- Author: Elex
-- Date: 2019-04-04 Thursday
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
local MergeServerLoginView_ui = class("MergeServerLoginView_ui")

--#ui propertys


--#function
function MergeServerLoginView_ui:create(owner, viewType, paramTable)
	local ret = MergeServerLoginView_ui.new()
	CustomUtility:DoRes(100, true)
	CustomUtility:LoadUi("MergeServerLoginView.ccbi", ret, owner, true, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function MergeServerLoginView_ui:initLang()
end

function MergeServerLoginView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function MergeServerLoginView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return MergeServerLoginView_ui

