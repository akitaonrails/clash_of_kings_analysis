----------------------------
-- Author: Elex
-- Date: 2024-03-28 Thursday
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
local SkyBuildDetailView_ui = class("SkyBuildDetailView_ui")

--#ui propertys


--#function
function SkyBuildDetailView_ui:create(owner, viewType, paramTable)
	local ret = SkyBuildDetailView_ui.new()
	CustomUtility:DoRes(500, true)
	CustomUtility:DoRes(504, true)
	CustomUtility:LoadUi("skyBuildDetailView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyBuildDetailView_ui:initLang()
end

function SkyBuildDetailView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyBuildDetailView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyBuildDetailView_ui:onTipBtnClick(pSender, event)
	ButtonSmoker:forwardFunction(self, "onTipBtnClick", pSender, event)
end

return SkyBuildDetailView_ui

