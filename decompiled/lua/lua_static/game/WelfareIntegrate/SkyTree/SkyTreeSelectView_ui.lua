----------------------------
-- Author: Elex
-- Date: 2024-04-29 Monday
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
local SkyTreeSelectView_ui = class("SkyTreeSelectView_ui")

--#ui propertys


--#function
function SkyTreeSelectView_ui:create(owner, viewType, paramTable)
	local ret = SkyTreeSelectView_ui.new()
	CustomUtility:DoRes(666, true)
	CustomUtility:LoadUi("SkyTreeSelectView.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function SkyTreeSelectView_ui:initLang()
	LabelSmoker:setText(self.m_lbBtn, "110031")
end

function SkyTreeSelectView_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function SkyTreeSelectView_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function SkyTreeSelectView_ui:onClickBtn(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtn", pSender, event)
end

return SkyTreeSelectView_ui

