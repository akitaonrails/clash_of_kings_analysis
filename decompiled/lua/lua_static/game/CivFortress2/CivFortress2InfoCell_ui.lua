----------------------------
-- Author: Elex
-- Date: 2019-04-23 Tuesday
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
local CivFortress2InfoCell_ui = class("CivFortress2InfoCell_ui")

--#ui propertys


--#function
function CivFortress2InfoCell_ui:create(owner, viewType, paramTable)
	local ret = CivFortress2InfoCell_ui.new()
	CustomUtility:DoRes(305, true)
	CustomUtility:LoadUi("CivFortress2InfoCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CivFortress2InfoCell_ui:initLang()
	ButtonSmoker:setText(self.m_btnBack, "115157")
end

function CivFortress2InfoCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CivFortress2InfoCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CivFortress2InfoCell_ui:onClickBack(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickBack", pSender, event)
end

return CivFortress2InfoCell_ui

