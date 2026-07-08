----------------------------
-- Author: Elex
-- Date: 2024-01-15 Monday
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
local PVEBuildPayItemView_ui = class("PVEBuildPayItemView_ui")

--#ui propertys


--#function
function PVEBuildPayItemView_ui:create(owner, viewType, paramTable)
	local ret = PVEBuildPayItemView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("PVEBuildPayItemView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function PVEBuildPayItemView_ui:initLang()
end

function PVEBuildPayItemView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function PVEBuildPayItemView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function PVEBuildPayItemView_ui:onClickBtnExplore(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnExplore", pSender, event)
end

return PVEBuildPayItemView_ui

