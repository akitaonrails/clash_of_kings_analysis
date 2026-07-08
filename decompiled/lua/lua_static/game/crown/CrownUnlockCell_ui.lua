----------------------------
-- Author: Elex
-- Date: 2018-10-29 Monday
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
local CrownUnlockCell_ui = class("CrownUnlockCell_ui")

--#ui propertys


--#function
function CrownUnlockCell_ui:create(owner, viewType, paramTable)
	local ret = CrownUnlockCell_ui.new()
	CustomUtility:DoRes(8, true)
	CustomUtility:LoadUi("CrownUnlockCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function CrownUnlockCell_ui:initLang()
	ButtonSmoker:setText(self.m_get1Btn, "5600240")
end

function CrownUnlockCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function CrownUnlockCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function CrownUnlockCell_ui:onGet1Click(pSender, event)
	ButtonSmoker:forwardFunction(self, "onGet1Click", pSender, event)
end

return CrownUnlockCell_ui

