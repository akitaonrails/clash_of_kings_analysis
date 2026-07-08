----------------------------
-- Author: Elex
-- Date: 2021-12-09 Thursday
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
local AvatarFetterGroupCell_ui = class("AvatarFetterGroupCell_ui")

--#ui propertys


--#function
function AvatarFetterGroupCell_ui:create(owner, viewType, paramTable)
	local ret = AvatarFetterGroupCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("AvatarFetterGroupCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function AvatarFetterGroupCell_ui:initLang()
	LabelSmoker:setText(self.m_previewText1, "169964")
	LabelSmoker:setText(self.m_previewText2, "169964")
	LabelSmoker:setText(self.m_previewText3, "169964")
end

function AvatarFetterGroupCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function AvatarFetterGroupCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

return AvatarFetterGroupCell_ui

