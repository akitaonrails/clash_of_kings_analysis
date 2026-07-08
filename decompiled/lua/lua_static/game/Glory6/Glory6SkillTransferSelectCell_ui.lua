----------------------------
-- Author: Elex
-- Date: 2018-08-02 Thursday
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
local Glory6SkillTransferSelectCell_ui = class("Glory6SkillTransferSelectCell_ui")

--#ui propertys


--#function
function Glory6SkillTransferSelectCell_ui:create(owner, viewType, paramTable)
	local ret = Glory6SkillTransferSelectCell_ui.new()
	CustomUtility:LoadUi("Glory6SkillTransferSelectCell.ccbi", ret, owner, false, viewType, paramTable)
	NodeSmoker:registerNodeEvent(ret)
	ret:initLang()
	return ret
end

function Glory6SkillTransferSelectCell_ui:initLang()
end

function Glory6SkillTransferSelectCell_ui:onEnter()
	NodeSmoker:forwardFunction(self, "onEnter")
end

function Glory6SkillTransferSelectCell_ui:onExit()
	NodeSmoker:forwardFunction(self, "onExit")
end

function Glory6SkillTransferSelectCell_ui:onClickSelect(pSender, event)
	ButtonSmoker:forwardFunction(self, "onClickSelect", pSender, event)
end

return Glory6SkillTransferSelectCell_ui

