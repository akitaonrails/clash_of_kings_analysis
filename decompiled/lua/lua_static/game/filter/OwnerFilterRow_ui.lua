----------------------------
-- Author: Elex
-- Date: 2024-08-16 Friday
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
local OwnerFilterRow_ui = class("OwnerFilterRow_ui")

--#ui propertys


--#function
function OwnerFilterRow_ui:create(owner, viewType, paramTable)
	local ret = OwnerFilterRow_ui.new()
	CustomUtility:LoadUi("OwnerFilterRow.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function OwnerFilterRow_ui:initLang()
	LabelSmoker:setText(self.m_labelGemSite, "119014")
end

function OwnerFilterRow_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function OwnerFilterRow_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function OwnerFilterRow_ui:onClickBtnGemSite(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBtnGemSite", pSender, event)
end

return OwnerFilterRow_ui

